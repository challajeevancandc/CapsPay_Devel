package com.capspay.utils;

import javax.servlet.http.Cookie;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

public class CommonUtil {

	public static String Decrypt(String str) {
		if (str == null) str = "";
		str = (str == "undefined" || str == "null") ? "" : str;
		try {
			int key = 146;
			int pos = 0;
			String ostr = "";
			while (pos < str.length()) {
				ostr = ostr + fromCharCode(key ^ str.charAt(pos));
				pos += 1;
			}
			return ostr;
		} catch (Exception ex) {
			return ex.getMessage();
		}
	}
	
	private static String fromCharCode(int... codePoints) {
		StringBuilder builder = new StringBuilder(codePoints.length);
		for (int codePoint : codePoints) {
			builder.append(Character.toChars(codePoint));
		}
		return builder.toString();
	}
	
	public static void eraseCookie(HttpServletRequest req, HttpServletResponse resp) {
	    Cookie[] cookies = req.getCookies();
	    if (cookies != null)
	        for (Cookie cookie : cookies) {
	            cookie.setValue("");
	            cookie.setPath("/");
	            cookie.setMaxAge(0);
	            resp.addCookie(cookie);
	        }
	}

}
