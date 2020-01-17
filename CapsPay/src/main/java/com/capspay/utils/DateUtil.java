package com.capspay.utils;

import java.text.DateFormat;
import java.text.ParseException;
import java.text.SimpleDateFormat;
import java.util.Calendar;
import java.util.Date;
import java.util.TimeZone;

public class DateUtil {
	static SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd");
	
	public static Date parseDate(String strDate) throws ParseException {
		return sdf.parse(strDate);
	}
	
	public static String getCurrentDate() {
		return sdf.format(new Date());
	}
	
	public static String getCurrentDateByFormat(String format) {
		SimpleDateFormat dateFormat = new SimpleDateFormat(format);
		Calendar cal = Calendar.getInstance();
		return dateFormat.format(cal.getTime());
	}
	
	public static String getFormatDate(Date date) {
		return sdf.format(date);
	}
	
	public static Date getFullDate() {
		return Calendar.getInstance().getTime();
	}
	
	public static String getNextDayDateString() {
		Date dt = new Date();
		Calendar c = Calendar.getInstance(); 
		c.setTime(dt); 
		c.add(Calendar.DATE, 1);
		dt = c.getTime();
		DateFormat formatter = new SimpleDateFormat("yyyy-MM-dd");
		String date = formatter.format(dt);
		return date;
	}

	 public static int getHour24HourFormat() {
        Date date = new Date();
        // date.setHours(date.getHours() + 8);
        System.out.println(date);
        SimpleDateFormat simpDate;
        simpDate = new SimpleDateFormat("kk");
        String dateStr = simpDate.format(date);
        int hour = Integer.parseInt(dateStr);
        return hour;
    }
    
	public static boolean checkDateCompare(String fromDateStr, String toDateStr) throws ParseException {
		Date fromDate = sdf.parse(fromDateStr);
		Date toDate = sdf.parse(toDateStr);
		if (fromDate.getTime() < toDate.getTime()) {
			return true;
		}
		return false;
	}
	
	public static long differenceTwoDatesInMinutes(Date d2, Date d1) {
		long diff = d2.getTime() - d1.getTime();
		long diffMinutes = diff / (60 * 1000);
		return diffMinutes;
	}
	
	public static int getYear(String strDate) throws ParseException {
		Date date = sdf.parse(strDate);
		return Integer.parseInt(new SimpleDateFormat("yyyy").format(date));
	}
	
	public static String convertESTtoPST(String strDate) throws Exception {
		SimpleDateFormat s = new SimpleDateFormat("yyyy-MM-dd hh:mm:ss");
		Date d = s.parse(strDate);
		// set timezone to SimpleDateFormat
		s.setTimeZone(TimeZone.getTimeZone("PST"));
		// return Date in required format with timezone as String
		return s.format(d);
	}
}
