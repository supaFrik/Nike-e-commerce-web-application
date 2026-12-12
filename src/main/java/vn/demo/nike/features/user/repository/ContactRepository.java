package vn.demo.nike.features.user.repository;

import org.springframework.data.jpa.repository.JpaRepository;
import vn.demo.nike.features.user.entity.Contact;

import java.util.List;

public interface ContactRepository extends JpaRepository<Contact, Long> {
    List<Contact> findAllByOrderByCreateDateDesc();
}
