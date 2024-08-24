package com.capspay.utils;

import org.jfree.data.time.Day;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.text.DateFormat;
import java.text.ParseException;
import java.text.SimpleDateFormat;
import java.time.temporal.ChronoUnit;
import java.util.Calendar;
import java.util.Date;
import java.util.GregorianCalendar;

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
	
	public static Integer convertTenthOfHourToMinutes(BigDecimal invadedTime) {
		float tenthHours = invadedTime.floatValue() * 60; 
		return Math.round(tenthHours);
	}
	
	public static BigDecimal convertTenthOfMinutesToHours(int invadedhours) {
		BigDecimal hours = new BigDecimal(invadedhours).divide(new BigDecimal(60), 2, RoundingMode.HALF_UP); 
		return hours;
	}
	
	public static boolean checkTimeBefore430(String date) throws ParseException {
		Calendar yesterday = Calendar.getInstance();
		yesterday.add(Calendar.DATE, -1);
		yesterday.set(Calendar.HOUR_OF_DAY, 16);
		yesterday.set(Calendar.MINUTE, 30);
	    
		
		SimpleDateFormat dateFormat = new SimpleDateFormat("yyyy-MM-dd HH:mm:ss");
		Date achDebitDateD = dateFormat.parse(date);
		Calendar achDebitDate = Calendar.getInstance();
		achDebitDate.setTime(achDebitDateD);
		
		Calendar today = Calendar.getInstance();

		//Checking achDebit date is after 16:30 yesterday or not
		if(achDebitDate.get(Calendar.DATE) == today.get(Calendar.DATE)){
			if((achDebitDate.get(Calendar.HOUR_OF_DAY) == 16  && achDebitDate.get(Calendar.MINUTE) >= 30) 
					|| (achDebitDate.get(Calendar.HOUR_OF_DAY) > 16)) {
				return true;
			}
		}  else if(achDebitDate.get(Calendar.DATE) == yesterday.get(Calendar.DATE)
				&& today.get(Calendar.HOUR_OF_DAY) >= 16 && 
				(today.get(Calendar.HOUR_OF_DAY) == 16 && today.get(Calendar.MINUTE) >= 30)){
			if((achDebitDate.get(Calendar.HOUR_OF_DAY) == 16  && achDebitDate.get(Calendar.MINUTE) >= 30) 
					|| (achDebitDate.get(Calendar.HOUR_OF_DAY) > 16)) {
				return true;
			} 
		} else {
			return false;
		}
		return false;
	}
	
	
	public static long convertDatePSTToUTC(String dateString) {
		org.joda.time.DateTimeZone californiaTimeZone = org.joda.time.DateTimeZone.forID( "America/Los_Angeles" );
		org.joda.time.format.DateTimeFormatter dateStringFormat = org.joda.time.format.DateTimeFormat.forPattern( "yyyy-MM-dd HH:mm:ss.SSS" ).withZone( californiaTimeZone );
		org.joda.time.DateTime californiaDateTime = dateStringFormat.parseDateTime( dateString );
		org.joda.time.DateTime utcDateTime = californiaDateTime.toDateTime( org.joda.time.DateTimeZone.UTC );
		return utcDateTime.getMillis();
	}
	public static long differenceTwoDatesInDays(String d1, String d2) throws Exception{
		long days = 0;
		try{
			Date date1 = sdf.parse(d1);
			Date date2 = sdf.parse(d2);
			long diff=	ChronoUnit.DAYS.between(date1.toInstant(),date2.toInstant());
			days = diff;
		}
		catch(Exception e){
			throw new Exception(e.getMessage());
		}
		return days+1;
	}
	public static void main(String[] args) throws ParseException {
		
		
		
	}
	
}
