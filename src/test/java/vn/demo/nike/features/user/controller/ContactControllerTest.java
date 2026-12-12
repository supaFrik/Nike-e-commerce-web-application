package vn.demo.nike.features.user.controller;

import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.ArgumentCaptor;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.http.ResponseEntity;
import org.springframework.validation.BeanPropertyBindingResult;
import org.springframework.web.servlet.mvc.support.RedirectAttributesModelMap;
import vn.demo.nike.features.user.entity.Contact;
import vn.demo.nike.features.user.repository.ContactRepository;
import vn.demo.nike.features.user.repository.UserRepository;
import vn.demo.nike.features.user.request.ContactForm;
import vn.demo.nike.features.user.request.CurrentUserProvider;

import java.util.List;
import java.util.Map;
import java.util.Optional;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
class ContactControllerTest {

    @Mock ContactRepository contactRepository;
    @Mock UserRepository userRepository;
    @Mock CurrentUserProvider currentUserProvider;
    @InjectMocks ContactController controller;

    @Test
    void submitSavesNormalizedContactAndRedirects() {
        ContactForm form = new ContactForm();
        form.setName("  Minh Nguyen ");
        form.setEmail("minh@example.com");
        form.setTopic("INVALID_TOPIC");
        form.setOrderCode(" #NK-000001 ");
        form.setMessage("Can ho tro doi size giay chay bo.");

        when(currentUserProvider.getCurrentUserId()).thenReturn(null);
        when(contactRepository.save(any(Contact.class))).thenAnswer(inv -> {
            Contact c = inv.getArgument(0);
            c.setId(42L);
            return c;
        });

        RedirectAttributesModelMap redirect = new RedirectAttributesModelMap();
        String view = controller.submitCustomerContact(form, new BeanPropertyBindingResult(form, "contactForm"), redirect);

        assertThat(view).isEqualTo("redirect:/contact#contact-form");
        assertThat(redirect.getFlashAttributes().get("contactSuccessId")).isEqualTo(42L);

        ArgumentCaptor<Contact> captor = ArgumentCaptor.forClass(Contact.class);
        verify(contactRepository).save(captor.capture());
        assertThat(captor.getValue().getTopic()).isEqualTo("GENERAL");
        assertThat(captor.getValue().getStatus()).isEqualTo("NEW");
        assertThat(captor.getValue().getOrderCode()).isEqualTo("#NK-000001");
    }

    @Test
    void adminListAndUpdateStatusWork() {
        Contact c = Contact.builder().name("Lan").email("lan@nike.vn").topic("RETURNS")
                .message("Muon doi tra don hang #1").status("NEW").build();
        c.setId(7L);

        when(contactRepository.findAllByOrderByCreateDateDesc()).thenReturn(List.of(c));
        Map<String, Object> list = controller.listContacts("NEW", "doi tra");
        assertThat(list.get("newCount")).isEqualTo(1L);
        assertThat((List<?>) list.get("items")).hasSize(1);

        when(contactRepository.findById(7L)).thenReturn(Optional.of(c));
        when(contactRepository.save(any(Contact.class))).thenAnswer(inv -> inv.getArgument(0));
        ResponseEntity<?> res = controller.updateContact(7L, new ContactController.UpdateContactRequest("RESOLVED", "Da lien he khach"));
        assertThat(res.getStatusCode().value()).isEqualTo(200);
        assertThat(c.getStatus()).isEqualTo("RESOLVED");
        assertThat(c.getResolvedAt()).isNotNull();
        assertThat(c.getAdminNote()).isEqualTo("Da lien he khach");
    }
}
