package com.capspay.utils;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.text.DateFormat;
import java.text.ParseException;
import java.text.SimpleDateFormat;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.time.format.DateTimeParseException;
import java.time.temporal.ChronoUnit;
import java.util.Calendar;
import java.util.Date;

public final class DateUtil {

    private DateUtil() {}

    private static final String DATE_FORMAT = "yyyy-MM-dd";
    private static final String DATE_TIME_FORMAT = "yyyy-MM-dd HH:mm:ss";

    private	static final  SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd");
    private static final DateTimeFormatter FORMATTER = DateTimeFormatter.ofPattern("yyyy-MM-dd");

    private static final DateTimeFormatter DATE_FORMATTER = DateTimeFormatter.ofPattern(DATE_FORMAT);
    private static final DateTimeFormatter DATE_TIME_FORMATTER = DateTimeFormatter.ofPattern(DATE_TIME_FORMAT);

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


    public static boolean isValidDateFormat(String dateStr) {
        try {
            LocalDate.parse(dateStr, FORMATTER);
            return true; // Valid format & valid date (e.g., rejects 2025-02-30)
        } catch (DateTimeParseException e) {
            return false; // Invalid format or invalid date
        }
    }


    // Start of day (00:00:00)
    public static String getStartOfDay(String dateStr) {
        LocalDate date = LocalDate.parse(dateStr, DATE_FORMATTER);
        LocalDateTime start = date.atStartOfDay();
        return start.format(DATE_TIME_FORMATTER);
    }

    // End of day (23:59:59)
    public static String getEndOfDay(String dateStr) {
        LocalDate date = LocalDate.parse(dateStr, DATE_FORMATTER);
        LocalDateTime end = date.atTime(23, 59, 59);
        return end.format(DATE_TIME_FORMATTER);
    }

}
