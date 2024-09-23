package com.capspay.utils;

public enum TimecardHeaderStatusUtils {
    QUEUE(1),
    RUNNING(2),
    PROCESSED(3),
    ERRORED(4),
    HTGHOMEERROR(5);

    private final Integer timecardHeaderStatus;

    TimecardHeaderStatusUtils(Integer timecardHeaderStatus) {
        this.timecardHeaderStatus=timecardHeaderStatus;
    }

    public Integer getTimecardHeaderStatusValue(){
        return this.timecardHeaderStatus;
    }

    public static Integer getStatusValue(String status){
        Integer statusValue = 0;
        for(TimecardHeaderStatusUtils st : TimecardHeaderStatusUtils.values()){
            if(st.name().equalsIgnoreCase(status))
                statusValue = st.getTimecardHeaderStatusValue();
        }
        return statusValue;
    }
}
