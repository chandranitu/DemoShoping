package com.demoshoping.auth.dto;

import lombok.Data;
import java.util.Set;

@Data
public class UserDto {
    private Long id;
    private String email;
    private String firstName;
    private String lastName;
    private String provider;
    private Set<String> roles;
}
