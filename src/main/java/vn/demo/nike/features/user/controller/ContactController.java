package vn.demo.nike.features.user.controller;

import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.validation.BindingResult;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;
import vn.demo.nike.features.user.entity.Contact;
import vn.demo.nike.features.user.entity.User;
import vn.demo.nike.features.user.repository.ContactRepository;
import vn.demo.nike.features.user.repository.UserRepository;
import vn.demo.nike.features.user.request.ContactForm;
import vn.demo.nike.features.user.request.CurrentUserProvider;

import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Set;

@Controller
@RequiredArgsConstructor
public class ContactController {

    private static final DateTimeFormatter TS_FMT = DateTimeFormatter.ofPattern("dd/MM/yyyy HH:mm");
    private static final Set<String> VALID_TOPICS = Set.of(
            "RETURNS", "DELIVERY", "ORDERS_PAYMENT", "SHOPPING", "MEMBERSHIP", "WARRANTY", "GENERAL"
    );
    private static final Set<String> VALID_STATUSES = Set.of("NEW", "IN_PROGRESS", "RESOLVED");

    private final ContactRepository contactRepository;
    private final UserRepository userRepository;
    private final CurrentUserProvider currentUserProvider;

    @GetMapping("/contact")
    public String customerContactPage(Model model) {
        if (!model.containsAttribute("contactForm")) {
            ContactForm form = new ContactForm();
            User current = resolveCurrentUser();
            if (current != null) {
                form.setName(current.getDisplayName());
                form.setEmail(current.getEmail());
            }
            model.addAttribute("contactForm", form);
        }
        return "user/contact";
    }

    @PostMapping("/contact")
    public String submitCustomerContact(
            @Valid @ModelAttribute("contactForm") ContactForm form,
            BindingResult bindingResult,
            RedirectAttributes redirectAttributes) {
        if (bindingResult.hasErrors()) {
            return "user/contact";
        }
        String topic = normalizeTopic(form.getTopic());
        String orderCode = form.getOrderCode() == null || form.getOrderCode().isBlank()
                ? null
                : form.getOrderCode().trim();

        Contact saved = contactRepository.save(Contact.builder()
                .user(resolveCurrentUser())
                .name(form.getName().trim())
                .email(form.getEmail().trim())
                .topic(topic)
                .orderCode(orderCode)
                .message(form.getMessage().trim())
                .status("NEW")
                .build());

        redirectAttributes.addFlashAttribute("contactSuccessId", saved.getId());
        return "redirect:/contact#contact-form";
    }

    @GetMapping("/admin/contacts")
    @PreAuthorize("hasAnyRole('SUPPORT','MANAGER','ADMIN')")
    public String adminContactsPage() {
        return "administrator/contact/list";
    }

    @GetMapping("/admin/api/contacts")
    @ResponseBody
    @PreAuthorize("hasAnyRole('SUPPORT','MANAGER','ADMIN')")
    public Map<String, Object> listContacts(
            @RequestParam(required = false) String status,
            @RequestParam(required = false) String q) {
        // ponytail: in-memory filter on full table, switch to JPA Specification when >5k rows
        List<Contact> all = contactRepository.findAllByOrderByCreateDateDesc();
        long newCount = all.stream().filter(c -> "NEW".equals(c.getStatus())).count();
        long inProgressCount = all.stream().filter(c -> "IN_PROGRESS".equals(c.getStatus())).count();
        long resolvedCount = all.stream().filter(c -> "RESOLVED".equals(c.getStatus())).count();

        String statusFilter = status == null ? "ALL" : status.trim().toUpperCase(Locale.ROOT);
        String needle = q == null ? "" : q.trim().toLowerCase(Locale.ROOT);

        List<ContactItemDto> items = all.stream()
                .filter(c -> "ALL".equals(statusFilter) || statusFilter.equals(c.getStatus()))
                .filter(c -> needle.isEmpty() || matchesQuery(c, needle))
                .map(this::toDto)
                .toList();

        return Map.of(
                "total", all.size(),
                "newCount", newCount,
                "inProgressCount", inProgressCount,
                "resolvedCount", resolvedCount,
                "items", items
        );
    }

    @PatchMapping("/admin/api/contacts/{id}")
    @ResponseBody
    @PreAuthorize("hasAnyRole('SUPPORT','MANAGER','ADMIN')")
    public ResponseEntity<?> updateContact(@PathVariable Long id, @RequestBody UpdateContactRequest req) {
        Contact contact = contactRepository.findById(id).orElse(null);
        if (contact == null) {
            return ResponseEntity.notFound().build();
        }
        if (req.status() != null && !req.status().isBlank()) {
            String next = req.status().trim().toUpperCase(Locale.ROOT);
            if (!VALID_STATUSES.contains(next)) {
                return ResponseEntity.badRequest().body(Map.of("message", "Trạng thái không hợp lệ."));
            }
            contact.setStatus(next);
            contact.setResolvedAt("RESOLVED".equals(next) ? LocalDateTime.now() : null);
        }
        if (req.adminNote() != null) {
            String note = req.adminNote().trim();
            if (note.length() > 500) {
                return ResponseEntity.badRequest().body(Map.of("message", "Ghi chú tối đa 500 ký tự."));
            }
            contact.setAdminNote(note.isEmpty() ? null : note);
        }
        return ResponseEntity.ok(toDto(contactRepository.save(contact)));
    }

    @DeleteMapping("/admin/api/contacts/{id}")
    @ResponseBody
    @PreAuthorize("hasAnyRole('SUPPORT','MANAGER','ADMIN')")
    public ResponseEntity<?> deleteContact(@PathVariable Long id) {
        if (!contactRepository.existsById(id)) {
            return ResponseEntity.notFound().build();
        }
        contactRepository.deleteById(id);
        return ResponseEntity.ok(Map.of("deleted", id));
    }

    private User resolveCurrentUser() {
        Long userId = currentUserProvider.getCurrentUserId();
        return userId == null ? null : userRepository.findById(userId).orElse(null);
    }

    private String normalizeTopic(String raw) {
        if (raw == null || raw.isBlank()) return "GENERAL";
        String up = raw.trim().toUpperCase(Locale.ROOT);
        return VALID_TOPICS.contains(up) ? up : "GENERAL";
    }

    private boolean matchesQuery(Contact c, String needle) {
        return contains(c.getName(), needle)
                || contains(c.getEmail(), needle)
                || contains(c.getTopic(), needle)
                || contains(c.getOrderCode(), needle)
                || contains(c.getMessage(), needle)
                || contains(c.getAdminNote(), needle)
                || String.valueOf(c.getId()).contains(needle);
    }

    private boolean contains(String val, String needle) {
        return val != null && val.toLowerCase(Locale.ROOT).contains(needle);
    }

    private ContactItemDto toDto(Contact c) {
        return new ContactItemDto(
                c.getId(),
                c.getName(),
                c.getEmail(),
                c.getTopic(),
                c.getOrderCode(),
                c.getMessage(),
                c.getStatus(),
                c.getAdminNote(),
                c.getCreateDate() != null ? c.getCreateDate().format(TS_FMT) : "",
                c.getResolvedAt() != null ? c.getResolvedAt().format(TS_FMT) : ""
        );
    }

    public record UpdateContactRequest(String status, String adminNote) {}

    public record ContactItemDto(
            Long id,
            String name,
            String email,
            String topic,
            String orderCode,
            String message,
            String status,
            String adminNote,
            String createdAt,
            String resolvedAt
    ) {}
}
