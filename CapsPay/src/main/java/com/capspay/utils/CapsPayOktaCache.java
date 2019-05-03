package com.capspay.utils;

import java.util.HashMap;

public class CapsPayOktaCache {
	private static final ThreadLocal<HashMap<String,Long>> threadLocal = new ThreadLocal<HashMap<String,Long>>(){
		public HashMap<String, Long> initialValue() {
	           return new HashMap<String, Long>();
	          }
	     };
	
	public static HashMap<String, Long> securedTokenCache = getSecuredTokenCache();
	private static HashMap<String, Long> getSecuredTokenCache() {
		return threadLocal.get();
	}
}
