package com.bailgada.security;

import com.bailgada.user.User;
import com.bailgada.user.UserRepository;
import org.springframework.security.core.userdetails.UserDetails;
import org.springframework.security.core.userdetails.UserDetailsService;
import org.springframework.security.core.userdetails.UsernameNotFoundException;
import org.springframework.stereotype.Service;

/**
 * डेटाबेसवरून वापरकर्ता लोड करणे.
 */
@Service
public class CustomUserDetailsService implements UserDetailsService {

    private final UserRepository userRepository;

    public CustomUserDetailsService(UserRepository userRepository) {
        this.userRepository = userRepository;
    }

    @Override
    public UserDetails loadUserByUsername(String mobile) throws UsernameNotFoundException {
        User user = userRepository.findByMobile(mobile)
                .orElseThrow(() -> new UsernameNotFoundException("वापरकर्ता सापडला नाही"));
        return new AppUserPrincipal(user);
    }

    public AppUserPrincipal loadById(Long id) {
        User user = userRepository.findById(id)
                .orElseThrow(() -> new UsernameNotFoundException("वापरकर्ता सापडला नाही"));
        return new AppUserPrincipal(user);
    }
}
