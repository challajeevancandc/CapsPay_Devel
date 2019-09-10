package com.capspay.utils;

import java.util.Base64;

public class Base64Util {
	public static String encode(String data) {  
		// Getting encoder  
		Base64.Encoder encoder = Base64.getEncoder();  
		// Encoding string  
		String str = encoder.encodeToString(data.getBytes());  
		//System.out.println("Encoded string: "+str);  
		return str;
	}

	public static String decode(String data) {
		// Getting decoder  
		Base64.Decoder decoder = Base64.getDecoder();  
		// Decoding string  
		String dStr = new String(decoder.decode(data));  
		//System.out.println("Decoded string: "+dStr);  
		return dStr;
	}
	
	
}
