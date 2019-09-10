package com.capspay.config;

import java.util.ArrayList;
import java.util.Collection;
import java.util.List;

import org.springframework.security.core.GrantedAuthority;
import org.springframework.security.core.authority.SimpleGrantedAuthority;
import org.springframework.security.core.userdetails.UserDetails;

import com.capspay.dto.security.UserDto;

public class MyUserPrincipal implements UserDetails {
	private UserDto userDto;

	public MyUserPrincipal(UserDto userDto) {
		this.userDto = userDto;
	}
	@Override
	public Collection<? extends GrantedAuthority> getAuthorities() {
		 List<GrantedAuthority> grantedAuthorityList = new ArrayList<GrantedAuthority>();
		    grantedAuthorityList.add(new SimpleGrantedAuthority("ROLE_USER"));
		return grantedAuthorityList;
	}

	@Override
	public String getPassword() {
		return userDto.getPasswordHash();
	}

	@Override
	public String getUsername() {
		return userDto.getUserId();
	}

	@Override
	public boolean isAccountNonExpired() {
		return true;
	}

	@Override
	public boolean isAccountNonLocked() {
		return false;
	}

	@Override
	public boolean isCredentialsNonExpired() {
		return false;
	}

	@Override
	public boolean isEnabled() {
		return false;
	}

}
