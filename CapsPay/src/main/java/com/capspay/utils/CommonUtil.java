package com.capspay.utils;

import java.io.UnsupportedEncodingException;
import java.net.URLEncoder;

import javax.servlet.http.Cookie;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import com.fasterxml.jackson.core.JsonProcessingException;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.itextpdf.text.pdf.PdfStructTreeController.returnType;

public class CommonUtil {
	public static final ObjectMapper mapper = new ObjectMapper();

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
	
	public static String fetchLongTimeFromCookie(String str) {
		String num = str.split("BO3")[1];
		StringBuilder strBuilder =new StringBuilder();
		for (int i = 0; i < num.length(); i++) {
			if(i== 0 || (i%2 == 0)) {
				strBuilder.append(num.charAt(i));
			}
		}
		return strBuilder.toString();
	}
	
	private static String fromCharCode(int... codePoints) {
		StringBuilder builder = new StringBuilder(codePoints.length);
		for (int codePoint : codePoints) {
			builder.append(Character.toChars(codePoint));
		}
		return builder.toString();
	}
	
	public static void eraseCookie(HttpServletRequest req, HttpServletResponse resp) throws UnsupportedEncodingException {
	    Cookie[] cookies = req.getCookies();
	    if (cookies != null)
	        for (Cookie cookie : cookies) {
	            cookie.setValue("");
	            cookie.setPath("/");
	            cookie.setMaxAge(0);
	            resp.addCookie(cookie);
	        }
	}
	
	public static String convertObjectToStr(Object obj) throws JsonProcessingException {
		return mapper.writeValueAsString(obj);
	}
	
	public static boolean validateBankRoutingNumber(String strBankRoute) {
		if(strBankRoute.length() > 9) {
			return false;
		}
		Integer bankRouteCheckSum = 3 * (Integer.parseInt("" + strBankRoute.charAt(0)) + Integer.parseInt("" + strBankRoute.charAt(3)) + Integer.parseInt("" + strBankRoute.charAt(6))) + 7 * (Integer.parseInt("" + strBankRoute.charAt(1)) + Integer.parseInt("" + strBankRoute.charAt(4)) + Integer.parseInt("" + strBankRoute.charAt(7)))
				+ ((Integer.parseInt("" + strBankRoute.charAt(2)) + Integer.parseInt("" + strBankRoute.charAt(5)) + Integer.parseInt("" + strBankRoute.charAt(8))));

		if (bankRouteCheckSum != 0 && bankRouteCheckSum % 10 == 0) {
			return true;
		} else {
			return false;
		}
	}
	
}
