package vn.demo.nike.shared.validation;

import jakarta.validation.Constraint;
import jakarta.validation.Payload;

import java.lang.annotation.Documented;
import java.lang.annotation.ElementType;
import java.lang.annotation.Retention;
import java.lang.annotation.RetentionPolicy;
import java.lang.annotation.Target;

@Documented
@Constraint(validatedBy = Model3dUrlValidator.class)
@Target({ElementType.FIELD, ElementType.PARAMETER})
@Retention(RetentionPolicy.RUNTIME)
public @interface ValidModel3dUrl {
    String message() default "3D model URL must be a public http(s) URL ending in .glb or .gltf";

    Class<?>[] groups() default {};

    Class<? extends Payload>[] payload() default {};
}
