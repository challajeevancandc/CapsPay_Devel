package com.capspay.utils.reports;

import java.util.Date;

import org.joda.time.DateTime;
import org.joda.time.Interval;
import org.joda.time.Period;
import org.joda.time.format.DateTimeFormat;
import org.joda.time.format.PeriodFormatter;
import org.joda.time.format.PeriodFormatterBuilder;

public class ReportEvent {

	private String eventDesc;
	private DateTime start;
	private DateTime end;
	private DateTime isErrored;
	private String noErrMsg = "";
	
	public ReportEvent() { }
	
	public ReportEvent(String desc, DateTime time){
		this.eventDesc = desc;
		this.start = time;
	}
	
	public ReportEvent(String desc, DateTime start, DateTime end){
		this.eventDesc = desc;
		this.start = start;
		this.end = end;
	}
	
	public ReportEvent(String desc){
		this.eventDesc = desc;
		this.start = new DateTime();
	}
	
	public String getEventDesc() {
		return eventDesc;
	}
	public void setEventDesc(String eventDesc) {
		this.eventDesc = eventDesc;
	}
	public DateTime getStart() {
		return start;
	}
	public void setStart(DateTime time) {
		this.start = time;
	}

	public DateTime getEnd() {
		if(end==null) setEnd();
		return end;
	}

	public void setEnd(DateTime end) {
		this.end = end;
	}

	public void setEnd() {
		this.end = new DateTime();
	}
	
	private static final PeriodFormatter hrMinsSecMillis = new PeriodFormatterBuilder()
		.printZeroAlways()
		.minimumPrintedDigits(2)
		.appendHours()
		.appendLiteral(":")
		.appendMinutes()
		.appendLiteral(":")
		.appendSecondsWithMillis()
		.toFormatter();
	public String elapsed(){
		Period interval = new Interval(start,end).toPeriod();
		return hrMinsSecMillis.print(interval);
	}
	
	public Long elapsedMilliSeconds(){
		return end.getMillis() - start.getMillis();
	}

	public String isErrored() {
		if(isErrored == null)
			return noErrMsg;
		else
			return isErrored.toString(DateTimeFormat.fullDateTime());
	}

	public void setErrored(Date date) {
		this.isErrored = new DateTime(date);
	}
}
