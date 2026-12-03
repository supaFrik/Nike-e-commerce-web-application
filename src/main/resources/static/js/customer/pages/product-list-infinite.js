(function(){
  function swapCardThumbnail(thumbBtn){
    if(!thumbBtn) return;
    var card = thumbBtn.closest(".product-card");
    if(!card) return;
    var mainImg = card.querySelector(".product-card__img-link-overlay img");
    var nextSrc = thumbBtn.getAttribute("data-thumb-src");
    if(mainImg && nextSrc){
      mainImg.src = nextSrc;
    }
    var siblings = card.querySelectorAll(".product-card__color-thumb");
    for(var i = 0; i < siblings.length; i++){
      siblings[i].classList.remove("is-active");
    }
    thumbBtn.classList.add("is-active");
  }

  document.addEventListener("mouseover", function(e){
    var btn = e.target && e.target.closest ? e.target.closest(".product-card__color-thumb") : null;
    if(btn) swapCardThumbnail(btn);
  });

  document.addEventListener("click", function(e){
    var btn = e.target && e.target.closest ? e.target.closest(".product-card__color-thumb") : null;
    if(btn){
      e.preventDefault();
      e.stopPropagation();
      swapCardThumbnail(btn);
    }
  });

  var stateEl = document.getElementById("infinite-scroll-state");
  var gridEl = document.getElementById("product-grid") || document.querySelector(".product-grid") || (stateEl ? stateEl.previousElementSibling : null);
  var sentinelEl = document.getElementById("infinite-scroll-sentinel");
  var loadingEl = document.getElementById("infinite-scroll-loading");
  var endEl = document.getElementById("infinite-scroll-end");
  if(!stateEl || !gridEl || !sentinelEl) return;

  var ctx = stateEl.dataset.contextPath || "";
  var currentPage = parseInt(stateEl.dataset.currentPage || "0", 10);
  var hasNext = stateEl.dataset.hasNext === "true";
  var categoryId = stateEl.dataset.categoryId || "";
  var productType = stateEl.dataset.type || "";
  var sort = stateEl.dataset.sort || "newest";
  var loading = false;

  var statusMap = { ACTIVE: "Mới ra mắt", FEW_LEFT: "Còn ít hàng", OUT_OF_STOCK: "Hết hàng" };

  function escapeHtml(s){
    return String(s == null ? "" : s)
      .replace(/&/g,"&amp;").replace(/</g,"&lt;").replace(/>/g,"&gt;")
      .replace(/"/g,"&quot;").replace(/'/g,"&#39;");
  }

  function formatVND(v){
    if(v == null || isNaN(Number(v))) return "";
    return Math.round(Number(v)).toLocaleString("vi-VN") + "₫";
  }

  function renderColorThumbnails(colorThumbnails, heroImg, productName){
    var thumbs = Array.isArray(colorThumbnails) ? colorThumbnails : [];
    if(thumbs.length === 0 && heroImg){
      thumbs = [{ colorName: productName || "Default", imageUrl: heroImg }];
    }
    if(thumbs.length === 0) return "";
    var max = Math.min(thumbs.length, 5);
    var html = '<div class="product-card__color-thumbs" data-color-thumbs>';
    for(var i = 0; i < max; i++){
      var t = thumbs[i];
      if(!t || !t.imageUrl) continue;
      var cls = i === 0 ? "product-card__color-thumb is-active" : "product-card__color-thumb";
      var imgUrl = escapeHtml(t.imageUrl);
      var cName = escapeHtml(t.colorName || "");
      html += '<button type="button" class="' + cls + '" data-thumb-src="' + imgUrl + '" aria-label="' + cName + '"><img src="' + imgUrl + '" alt="' + cName + '" loading="lazy"></button>';
    }
    if(thumbs.length > 5){
      html += '<span class="product-card__color-more">+' + (thumbs.length - 5) + '</span>';
    }
    html += '</div>';
    return html;
  }

  function createCard(p){
    var priceHtml = "";
    if(p.hasSale && p.salePrice){
      priceHtml = "<span class=\"sale-price\">"+escapeHtml(formatVND(p.salePrice))+"</span><span class=\"orig-price\" style=\"text-decoration:line-through;color:#777;margin-left:4px;\">"+escapeHtml(formatVND(p.price))+"</span>";
    } else {
      priceHtml = escapeHtml(formatVND(p.price));
    }
    var img = p.heroImg ? escapeHtml(p.heroImg) : (ctx + "/images/products/product-1.jpg");
    var status = statusMap[p.status] || p.status || "";
    var cat = escapeHtml(p.categoryName || "");
    var name = escapeHtml(p.name || "");
    var thumbsHtml = renderColorThumbnails(p.colorThumbnails, p.heroImg, p.name);
    return "<div class=\"product-card product-grid__card\" data-product-card=\"true\" role=\"article\"><div class=\"product-card__body\"><figure><a aria-label=\""+name+"\" href=\""+ctx+"/product-detail?id="+p.id+"\" class=\"product-card__img-link-overlay\"><div class=\"wall-image-loader content-card__image\"><img src=\""+img+"\" alt=\""+name+"\" loading=\"lazy\"></div></a>"+thumbsHtml+"<div class=\"product-card__info\"><div class=\"product_msg_info\"><div class=\"product-card__messaging\">"+escapeHtml(status)+"</div><div class=\"product-card__titles\"><div class=\"product-card__title\">"+name+"</div><div class=\"product-card__subtitle\">"+cat+"</div></div></div></div><div class=\"product-card__price-wrapper\"><div class=\"product-card__price-container\"><div class=\"product-card__price\">"+priceHtml+"</div></div></div></figure></div></div>";
  }

  function showEnd(){
    if(endEl) endEl.hidden = false;
    if(observer) observer.disconnect();
  }

  function loadNext(){
    if(loading || !hasNext) return;
    loading = true;
    if(loadingEl) loadingEl.hidden = false;
    var nextPage = currentPage + 1;
    var params = new URLSearchParams(window.location.search);
    params.set("page", String(nextPage));
    if(!params.has("sort") && sort) params.set("sort", sort);
    if(!params.has("categoryId") && categoryId) params.set("categoryId", categoryId);
    if(!params.has("type") && productType) params.set("type", productType);

    var url = ctx + "/products/list/data?" + params.toString();
    fetch(url, {headers: {"Accept":"application/json"}})
      .then(function(r){ if(!r.ok) throw new Error("http "+r.status); return r.json(); })
      .then(function(data){
        var content = data.content || [];
        if(content.length > 0){
          var frag = document.createDocumentFragment();
          var tmp = document.createElement("div");
          for(var i = 0; i < content.length; i++){
            tmp.innerHTML = createCard(content[i]);
            if(tmp.firstElementChild) frag.appendChild(tmp.firstElementChild);
          }
          gridEl.appendChild(frag);
        }
        currentPage = typeof data.page === "number" ? data.page : nextPage;
        hasNext = Boolean(data.hasNext);
        if(!hasNext) showEnd();
      })
      .catch(function(err){ console.error("Infinite scroll failed:", err); })
      .finally(function(){
        loading = false;
        if(loadingEl) loadingEl.hidden = true;
      });
  }

  var observer = new IntersectionObserver(function(entries){
    for(var i = 0; i < entries.length; i++){
      if(entries[i].isIntersecting) loadNext();
    }
  }, { rootMargin: "200px" });

  if(hasNext) observer.observe(sentinelEl);
  else showEnd();
})();
