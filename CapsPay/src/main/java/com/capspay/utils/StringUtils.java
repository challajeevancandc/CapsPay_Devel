package com.capspay.utils;

import java.util.HashMap;
import java.util.Hashtable;
import java.util.Iterator;
import java.util.Map;
import java.util.Map.Entry;



public class StringUtils
{

	static Map<String,String> html_specialchars_table = new HashMap<String, String>();
	static Map<String,String> encode_specialchars_table = new HashMap<String, String>();
	static {
		html_specialchars_table.put("&lt;","<");
		html_specialchars_table.put("&gt;",">");
		html_specialchars_table.put("&#65310;","＞");
		html_specialchars_table.put("&#65308;","＜");
		
		encode_specialchars_table.put("<", "&lt;");
		encode_specialchars_table.put(">", "&gt;");
		encode_specialchars_table.put("＞", "&#65310;");
		encode_specialchars_table.put("＜", "&#65308;");
	}
	
	
	public static String htmlspecialcharsDecode(String s){
		Iterator<Entry<String,String>> en = html_specialchars_table.entrySet().iterator();
		while(en.hasNext()){
			Entry<String,String> entry = en.next();
			String key = entry.getKey();
			String val = html_specialchars_table.get(key);
			s = s.replaceAll(key, val);
		}
		return s;
	}

	public static String htmlspecialcharsEncode(String s) throws Exception {
		Iterator<Entry<String,String>> en = encode_specialchars_table.entrySet().iterator();
		while(en.hasNext()){
			Entry<String,String> entry = en.next();
			String key = entry.getKey();
			if(s.contains("＞") || s.contains("＜")) {
				throw new Exception("System does not allow these unicode special characters: &#65308;  &#65310; ");
			}
			String val = encode_specialchars_table.get(key);
			s = s.replaceAll(key, val);
		}
		return s;
	}
}
