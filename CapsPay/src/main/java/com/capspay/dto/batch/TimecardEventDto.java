package com.capspay.dto.batch;

public class TimecardEventDto {

    private Long timecardHeaderId;

    public TimecardEventDto(Long timecardHeaderId) {
        this.timecardHeaderId = timecardHeaderId;
    }

    public Long getTimecardHeaderId() {
        return timecardHeaderId;
    }

    public void setTimecardHeaderId(Long timecardHeaderId) {
        this.timecardHeaderId = timecardHeaderId;
    }


}
