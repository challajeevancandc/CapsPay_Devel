package com.capspay.utils;

import java.util.ArrayList;
import java.util.List;

import org.json.simple.JSONArray;
import org.json.simple.JSONObject;
import org.json.simple.parser.JSONParser;
import org.json.simple.parser.ParseException;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
public class JsonUtil {
	private static final Logger logger = LoggerFactory.getLogger(JsonUtil.class);
	public static List<Filter> getJsonFilterObject(final String filterParam) {
		 JSONParser parser = new JSONParser();
		 List<Filter> filterList = new ArrayList<Filter>();
		 try {
			 JSONArray filterArray = (JSONArray) parser.parse(filterParam);
			 String valueString = null;
			 for (int i = 0;i < filterArray.size(); i++) {
				 Filter filter = new Filter();
				 JSONObject object = (JSONObject) filterArray.get(i);
				 if (object.get("value") != null) {
					 filter.setOperator(object.get("operator").toString());
					 filter.setProperty(object.get("property").toString());
					 valueString = object.get("value").toString();
					 if(valueString.contains("'")) {
						 valueString  =  valueString.replaceAll("'", "''");
					 }
					 filter.setValue(valueString);
				 }
				 filterList.add(filter);
			 }
			 
		 } catch (ParseException  pe) {
			 logger.error("Exception in Class : "+pe.getStackTrace()[1].getClassName()+" and Method : "+pe.getStackTrace()[1].getMethodName()+" : "+pe.getMessage());
		 }
		 
		return filterList;
	}
}
