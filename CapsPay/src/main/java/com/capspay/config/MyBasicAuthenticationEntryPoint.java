package com.capspay.config;

import java.io.IOException;
import java.io.PrintWriter;
import java.util.HashMap;
import java.util.Map;

import javax.servlet.ServletException;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import org.springframework.security.core.AuthenticationException;
import org.springframework.security.web.authentication.www.BasicAuthenticationEntryPoint;
import org.springframework.stereotype.Component;

import com.capspay.dto.security.AuthResponseDTO;
import com.fasterxml.jackson.databind.ObjectMapper;

@Component
public class MyBasicAuthenticationEntryPoint extends BasicAuthenticationEntryPoint {
 
    @Override
    public void commence
      (HttpServletRequest request, HttpServletResponse response, AuthenticationException authEx) 
      throws IOException, ServletException {
        response.addHeader("WWW-Authenticate", "Basic realm=" + getRealmName() );
        response.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
        PrintWriter writer = response.getWriter();
        AuthResponseDTO responseDTO = new AuthResponseDTO();
        responseDTO.setCode(401);
		responseDTO.setStatus("error");
		responseDTO.setMessage("Authentication failed");
		ObjectMapper mapper = new ObjectMapper();
        writer.println(mapper.writeValueAsString(responseDTO));
    }
 
    @Override
    public void afterPropertiesSet() throws Exception {
        setRealmName("CapsPay");
        super.afterPropertiesSet();
    }
}
