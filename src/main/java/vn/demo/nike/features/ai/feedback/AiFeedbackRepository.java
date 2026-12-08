package vn.demo.nike.features.ai.feedback;

import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface AiFeedbackRepository extends JpaRepository<AiFeedback, Long> {
    long countByRating(String rating);
    List<AiFeedback> findTop30ByRatingOrderByCreateDateDesc(String rating);
    List<AiFeedback> findTop30ByOrderByCreateDateDesc();
}
