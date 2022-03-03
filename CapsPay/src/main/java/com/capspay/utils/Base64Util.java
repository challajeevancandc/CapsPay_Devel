package com.capspay.utils;

import java.text.SimpleDateFormat;
import java.util.Base64;
import java.util.Date;

public class Base64Util {

	public static final String COLON = ":";

	public static final String BASIC="Basic ";
	public static String encode(String data) {  
		// Getting encoder  
		Base64.Encoder encoder = Base64.getEncoder();  
		// Encoding string  
		String str = encoder.encodeToString(data.getBytes());  
		////System.out.println("Encoded string: "+str);  
		return str;
	}

	public static String decode(String data) {
		// Getting decoder  
		Base64.Decoder decoder = Base64.getDecoder();  
		// Decoding string  
		String dStr = new String(decoder.decode(data));  
		////System.out.println("Decoded string: "+dStr);  
		return dStr;
	}

	public static String generateToken(String user, String pwd) {
		Date d = new Date();
		SimpleDateFormat formatter =new SimpleDateFormat("E MMM dd yyyy HH:mm:ss");  
		String date = formatter.format(d);
		StringBuilder builder = new StringBuilder(user);
		builder.append(COLON).append(pwd).append(ApplicationConstants.TK_SEPERATOR).append(date);
		return BASIC+ encode(builder.toString());
	}
}
