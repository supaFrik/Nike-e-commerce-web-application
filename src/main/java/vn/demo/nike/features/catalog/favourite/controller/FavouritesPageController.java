package vn.demo.nike.features.catalog.favourite.controller;

import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.GetMapping;

@Controller
public class FavouritesPageController {

    @GetMapping({"/favourites", "/wishlist"})
    public String favouritesPage() {
        return "user/favourites";
    }
}
