package ai.pricenova.controller;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.client.RestTemplate;

import java.util.*;

@RestController
@RequestMapping("/api")
@CrossOrigin(origins = "*")
public class PricingController {

    @Value("${pricenova.ml.url:http://localhost:5001}")
    private String mlServiceUrl;

    private final RestTemplate restTemplate = new RestTemplate();

    @GetMapping("/health")
    public Map<String, Object> health() {
        return Map.of(
            "status", "ok",
            "platform", "PriceNova – AI Pricing Intelligence",
            "tagline", "Smarter Pricing. Better Decisions."
        );
    }

    @GetMapping("/products/compare")
    public Map<String, Object> compareProduct() {
        List<Map<String, Object>> platforms = List.of(
            Map.of("platform", "Amazon", "price", 1499, "availability", "In Stock", "origin", "OBSERVED"),
            Map.of("platform", "Flipkart", "price", 1549, "availability", "In Stock", "origin", "OBSERVED"),
            Map.of("platform", "Other Seller", "price", 1479, "availability", "In Stock", "origin", "OBSERVED")
        );
        return Map.of(
            "productName", "Wireless Headphones",
            "purchaseCost", 1000,
            "lowestPrice", 1479,
            "recommendedSellingPrice", 1449,
            "expectedProfit", 449,
            "platforms", platforms
        );
    }

    @PostMapping("/pricing/recommend")
    public ResponseEntity<Map<String, Object>> recommend(@RequestBody Map<String, Object> payload) {
        try {
            @SuppressWarnings("unchecked")
            Map<String, Object> mlResp = restTemplate.postForObject(mlServiceUrl + "/predict", payload, Map.class);
            if (mlResp != null) {
                return ResponseEntity.ok(mlResp);
            }
        } catch (Exception ignored) {
        }
        double cost = payload.get("purchase_cost") != null ? ((Number) payload.get("purchase_cost")).doubleValue() : 1000.0;
        double rec = 1449.0;
        return ResponseEntity.ok(Map.of(
            "recommended_selling_price", rec,
            "expected_profit", rec - cost,
            "rationale", "Fallback recommendation balancing margin and competitor positioning.",
            "disclaimer", "Estimate only; ML service fallback active."
        ));
    }
}
