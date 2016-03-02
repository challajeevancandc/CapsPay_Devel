package com.capspay.utils.reports;

import java.util.Date;

import org.joda.time.DateTime;
import org.joda.time.Interval;
import org.joda.time.Period;
import org.joda.time.format.DateTimeFormat;
import org.joda.time.format.PeriodFormatter;
import org.joda.time.format.PeriodFormatterBuilder;

public class ReportEvent {

	private String eventDescription;
	private DateTime startTime;
	private DateTime endTime;
	private DateTime erroredTime;
	private String nonErrorMessage = "";

	public ReportEvent() {
	}

	public ReportEvent(String description, DateTime startTime) {
		this.eventDescription = description;
		this.startTime = startTime;
	}

	public ReportEvent(String description, DateTime startTime, DateTime endTime) {
		this.eventDescription = description;
		this.startTime = startTime;
		this.endTime = endTime;
	}

	public ReportEvent(String description) {
		this.eventDescription = description;
		this.startTime = new DateTime();
	}

	public String getEventDescription() {
		return eventDescription;
	}

	public void setEventDescription(String eventDesc) {
		this.eventDescription = eventDesc;
	}

	public DateTime getStartTime() {
		return startTime;
	}

	public void setStartTime(DateTime startTime) {
		this.startTime = startTime;
	}

	public DateTime getEndTime() {
		if (endTime == null)
			setEndTime();
		return endTime;
	}

	public void setEndTime(DateTime endTime) {
		this.endTime = endTime;
	}

	public void setEndTime() {
		this.endTime = new DateTime();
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

	public String elapsed() {
		Period interval = new Interval(startTime, endTime).toPeriod();
		return hrMinsSecMillis.print(interval);
	}

	public Long elapsedMilliSeconds() {
		return endTime.getMillis() - startTime.getMillis();
	}

	public String isErrored() {
		if (erroredTime == null)
			return nonErrorMessage;
		else
			return erroredTime.toString(DateTimeFormat.fullDateTime());
	}

	public void setErroredTime(Date date) {
		this.erroredTime = new DateTime(date);
	}
}
