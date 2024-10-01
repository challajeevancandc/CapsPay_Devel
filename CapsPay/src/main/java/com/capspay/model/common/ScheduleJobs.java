package com.capspay.model.common;

import lombok.Data;
import lombok.Getter;
import lombok.Setter;
import javax.persistence.*;
import java.io.Serializable;

@Data
@Getter
@Setter
@Entity
@Table(name = "Schedule_Jobs")
public class ScheduleJobs  implements Serializable {

    private static final long serialVersionUID = 1L;

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "Schedule_Job_Id")
    private Integer scheduleJobId;

    @Column(name = "Schedule_Job")
    private String scheduleJobName;

    @Column(name = "Created_On")
    private String createdOn;

    @Column(name = "Created_By")
    private  Integer createdBy;

    @Column(name = "Updated_On")
    private String updatedOn;

    @Column(name = "Updated_By")
    private Integer updatedBy;

    @Column(name = "Is_Deleted")
    private Integer isDeleted;

    @Column(name = "Recent_Job_Launch_Time")
    private String recentJobLauchTime;
}
