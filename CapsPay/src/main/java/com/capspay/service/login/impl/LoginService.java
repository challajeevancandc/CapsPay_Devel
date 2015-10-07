package com.capspay.service.login.impl;


import java.util.ArrayList;
import java.util.HashSet;
import java.util.List;
import java.util.Set;

import javax.transaction.Transactional;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.core.GrantedAuthority;
import org.springframework.security.core.authority.SimpleGrantedAuthority;
import org.springframework.security.core.userdetails.UserDetails;
import org.springframework.security.core.userdetails.UserDetailsService;
import org.springframework.security.core.userdetails.UsernameNotFoundException;
import org.springframework.stereotype.Service;

import com.capspay.dao.login.LoginDao;
import com.capspay.model.security.User;
import com.capspay.model.security.UserRolesMapping;

@Service(value = "loginService")
@Transactional
public class LoginService implements UserDetailsService {

	@Autowired
	LoginDao loginDao;
	
	@Override
	public UserDetails loadUserByUsername(final String userName)
			throws UsernameNotFoundException {
		User loginUser = loginDao.getUserByUserName(userName);
		return buildUserForAuthentication(loginUser, buildUserAuthority(loginUser.getUserRoleMappingList()));
	}

	private org.springframework.security.core.userdetails.User buildUserForAuthentication(User user, 
			List<GrantedAuthority> authorities) {
			return new org.springframework.security.core.userdetails.User(user.getUserId(), user.getPasswordHash(), 
				user.getIsActive() == 1d,  true, true, true, authorities);
		}

		@SuppressWarnings("unused")
		private List<GrantedAuthority> buildUserAuthority(List<UserRolesMapping> userRoleMappings) {

			Set<GrantedAuthority> setAuths = new HashSet<GrantedAuthority>();

			// Build user's authorities
			for (UserRolesMapping userRoleMapping : userRoleMappings) {
				setAuths.add(new SimpleGrantedAuthority("CAPS_ROLE"));
				break;
			}

			List<GrantedAuthority> Result = new ArrayList<GrantedAuthority>(setAuths);

			return Result;
		}
		
	public void setLoginDao(LoginDao loginDao) {
		this.loginDao = loginDao;
	}
}
