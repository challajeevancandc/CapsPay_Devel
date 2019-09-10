package com.capspay.config;

import java.time.Duration;
import java.util.ArrayList;
import java.util.Date;
import java.util.List;
import java.util.ResourceBundle;

import javax.servlet.http.HttpServletRequest;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.core.GrantedAuthority;
import org.springframework.security.core.authority.SimpleGrantedAuthority;
import org.springframework.security.core.userdetails.User;
import org.springframework.security.core.userdetails.UserDetails;
import org.springframework.security.core.userdetails.UserDetailsService;
import org.springframework.security.core.userdetails.UsernameNotFoundException;
import org.springframework.stereotype.Service;
import org.springframework.web.context.request.RequestContextHolder;
import org.springframework.web.context.request.ServletRequestAttributes;

import com.capspay.dao.login.LoginDao;
import com.capspay.dto.security.UserDto;
import com.capspay.utils.ApplicationConstants;
import com.capspay.utils.CapsPayOktaCache;
import com.okta.jwt.AccessTokenVerifier;
import com.okta.jwt.Jwt;
import com.okta.jwt.JwtVerificationException;
import com.okta.jwt.JwtVerifiers;

@Service("myUserDetailsService")
public class MyUserDetailsService implements UserDetailsService {

	@Autowired
	private LoginDao loginDao;
	

	public MyUserDetailsService() {
		super();
	}
	@Override
	public UserDetails loadUserByUsername(String username) {
		try {
			System.out.println("inside loadUserByUsername username :::" + username);
			UserDto userDto = loginDao.getUserDataByUserName(username);
			System.out.println(userDto);
			if (userDto == null) {
				throw new UsernameNotFoundException(username);
			}
			List<GrantedAuthority> authorities = new ArrayList<GrantedAuthority>();
			authorities.add(new SimpleGrantedAuthority("ROLE_USER"));
			UserDetails user = new User(username, userDto.getPasswordHash() + "#PWD#" +userDto.getSalt() , authorities);
			//System.out.println(user.getAuthorities());
			return user;
		} catch(Exception e) {
			e.printStackTrace();
			return null;
		}
	}
	
}
