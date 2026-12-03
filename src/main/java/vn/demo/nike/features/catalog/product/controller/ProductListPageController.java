package vn.demo.nike.features.catalog.product.controller;

import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.http.ResponseEntity;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseBody;
import vn.demo.nike.features.catalog.category.service.CategoryService;
import vn.demo.nike.features.catalog.product.dto.request.ProductListItemView;
import vn.demo.nike.features.catalog.product.service.ProductListService;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;

@Controller
@RequiredArgsConstructor
public class ProductListPageController {

    private final ProductListService productListService;
    private final CategoryService categoryService;

    @GetMapping("/products/list")
    public String list(Model model,
                       @RequestParam(required = false) Long categoryId,
                       @RequestParam(required = false) String type,
                       @RequestParam(required = false) List<String> genders,
                       @RequestParam(required = false) List<String> segments,
                       @RequestParam(required = false) Boolean sale,
                       @RequestParam(required = false) List<String> priceRanges,
                       @RequestParam(required = false) List<String> sizes,
                       @RequestParam(required = false) List<String> colors,
                       @RequestParam(required = false) List<String> sports,
                       @RequestParam(defaultValue = "newest") String sort,
                       @RequestParam(defaultValue = "0") int page) {
        ProductListService.ProductListFilter filter = buildFilter(
                categoryId, type, genders, segments, sale, priceRanges, sizes, colors, sports
        );

        Page<ProductListItemView> productPage = productListService.getFilteredProductList(filter, sort, page);
        String selectedCategoryName = resolveHeadingName(categoryId, genders, segments, sale, type);

        model.addAttribute("sort", sort);
        model.addAttribute("products", productPage.getContent());
        model.addAttribute("productPage", productPage);
        model.addAttribute("currentPage", productPage.getNumber());
        model.addAttribute("totalPages", productPage.getTotalPages());
        model.addAttribute("hasNext", productPage.hasNext());
        model.addAttribute("categories", categoryService.getAllCategories());
        model.addAttribute("selectedCategoryId", categoryId);
        model.addAttribute("selectedCategoryName", selectedCategoryName);
        model.addAttribute("selectedType", type);
        model.addAttribute("selectedGenders", wrapTokens(genders));
        model.addAttribute("selectedSegments", wrapTokens(segments));
        model.addAttribute("selectedPriceRanges", wrapTokens(priceRanges));
        model.addAttribute("selectedSizes", wrapTokens(sizes));
        model.addAttribute("selectedColors", wrapTokens(colors));
        model.addAttribute("selectedSports", wrapTokens(sports));
        model.addAttribute("availableSizes", productListService.getAvailableSizes());
        model.addAttribute("availableColors", productListService.getAvailableColorGroups());
        model.addAttribute("hasActiveFilters", filter.hasAdvancedFilters() || categoryId != null || (type != null && !type.isBlank()));
        model.addAttribute("totalProducts", productPage.getTotalElements());

        return "user/product-list";
    }

    @GetMapping("/products/list/data")
    @ResponseBody
    public ResponseEntity<Map<String, Object>> listData(
                       @RequestParam(required = false) Long categoryId,
                       @RequestParam(required = false) String type,
                       @RequestParam(required = false) List<String> genders,
                       @RequestParam(required = false) List<String> segments,
                       @RequestParam(required = false) Boolean sale,
                       @RequestParam(required = false) List<String> priceRanges,
                       @RequestParam(required = false) List<String> sizes,
                       @RequestParam(required = false) List<String> colors,
                       @RequestParam(required = false) List<String> sports,
                       @RequestParam(defaultValue = "newest") String sort,
                       @RequestParam(defaultValue = "0") int page) {
        ProductListService.ProductListFilter filter = buildFilter(
                categoryId, type, genders, segments, sale, priceRanges, sizes, colors, sports
        );

        Page<ProductListItemView> productPage = productListService.getFilteredProductList(filter, sort, page);
        Map<String, Object> res = new HashMap<>();
        res.put("content", productPage.getContent());
        res.put("page", productPage.getNumber());
        res.put("size", productPage.getSize());
        res.put("totalPages", productPage.getTotalPages());
        res.put("totalElements", productPage.getTotalElements());
        res.put("hasNext", productPage.hasNext());
        res.put("hasPrevious", productPage.hasPrevious());
        return ResponseEntity.ok(res);
    }

    private String resolveHeadingName(Long categoryId, List<String> genders, List<String> segments, Boolean sale, String type) {
        if (categoryId != null) {
            return categoryService.getCategoryNameById(categoryId);
        }
        List<String> parts = new ArrayList<>();
        if (Boolean.TRUE.equals(sale)) {
            parts.add("Giảm giá");
        }
        if (genders != null && genders.size() == 1) {
            switch (genders.get(0).trim().toUpperCase(Locale.ROOT)) {
                case "MEN" -> parts.add("Nam");
                case "WOMEN" -> parts.add("Nữ");
                case "KIDS" -> parts.add("Trẻ em");
                case "UNISEX" -> parts.add("Unisex");
                default -> { }
            }
        }
        if (segments != null && segments.size() == 1 && "KIDS".equalsIgnoreCase(segments.get(0).trim())) {
            if (!parts.contains("Trẻ em")) parts.add("Trẻ em");
        }
        if (type != null && !type.isBlank()) {
            parts.add(type.trim());
        }
        return parts.isEmpty() ? null : String.join(" · ", parts);
    }

    private String wrapTokens(List<String> values) {
        if (values == null || values.isEmpty()) {
            return "";
        }
        StringBuilder sb = new StringBuilder(",");
        for (String v : values) {
            if (v != null && !v.isBlank()) {
                sb.append(v.trim()).append(",");
            }
        }
        return sb.toString();
    }

    private ProductListService.ProductListFilter buildFilter(Long categoryId,
                                                             String type,
                                                             List<String> genders,
                                                             List<String> segments,
                                                             Boolean sale,
                                                             List<String> priceRanges,
                                                             List<String> sizes,
                                                             List<String> colors,
                                                             List<String> sports) {
        return ProductListService.ProductListFilter.builder()
                .categoryId(categoryId)
                .type(type)
                .genders(genders)
                .segments(segments)
                .sale(sale)
                .priceRanges(priceRanges)
                .sizes(sizes)
                .colors(colors)
                .sports(sports)
                .build();
    }
}
