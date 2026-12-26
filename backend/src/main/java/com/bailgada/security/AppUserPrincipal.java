package com.bailgada.security;

import com.bailgada.user.Role;
import com.bailgada.user.User;
import org.springframework.security.core.GrantedAuthority;
import org.springframework.security.core.authority.SimpleGrantedAuthority;
import org.springframework.security.core.userdetails.UserDetails;

import java.util.Collection;
import java.util.List;

/**
 * Spring Security साठी लॉगिन वापरकर्त्याचे प्रतिनिधित्व.
 */
public class AppUserPrincipal implements UserDetails {

    private final Long id;
    private final String mobile;
    private final String passwordHash;
    private final Role role;
    private final boolean active;
    private final boolean blocked;

    public AppUserPrincipal(User user) {
        this.id = user.getId();
        this.mobile = user.getMobile();
        this.passwordHash = user.getPasswordHash();
        this.role = user.getRole();
        this.active = user.isActive();
        this.blocked = user.isBlocked();
    }

    public Long getId() { return id; }
    public Role getRole() { return role; }

    @Override
    public Collection<? extends GrantedAuthority> getAuthorities() {
        return List.of(new SimpleGrantedAuthority("ROLE_" + role.name()));
    }

    @Override
    public String getPassword() { return passwordHash; }

    @Override
    public String getUsername() { return mobile; }

    @Override
    public boolean isAccountNonExpired() { return true; }

    @Override
    public boolean isAccountNonLocked() { return !blocked; }

    @Override
    public boolean isCredentialsNonExpired() { return true; }

    @Override
    public boolean isEnabled() { return active && !blocked; }
}
