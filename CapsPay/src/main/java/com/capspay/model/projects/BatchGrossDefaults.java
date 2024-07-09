package com.capspay.model.projects;

import lombok.Data;
import lombok.Getter;
import lombok.Setter;

import javax.persistence.*;
import java.math.BigDecimal;
import java.util.Date;

@Entity
@Table(name = "Pa_Batch_Gross_Defaults")
@Data
@Getter
@Setter
public class BatchGrossDefaults {
    private static final long serialVersionUID = 7884240614345426210L;

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "Batch_Gross_Defaults_Id")
    private Integer batchGrossDefaultId;

    @Column(name = "Batch_Id")
    private Long batchId;

    @Column(name = "Work_Start_Date")
    private String batchWorkStartDate;

    @Column(name = "Work_End_Date ")
    private String batchWorkEndDate;

    @Column(name = "Project_Location_Id")
    private Integer projectLocationId;

    @Column(name = "Payment_Type_Id")
    private Integer paymentTypeId;

    @Column(name = "Units")
    private BigDecimal grossUnits;

    @Column(name = "Amount")
    private BigDecimal grossAmount;

    @Column(name = "Is_Deleted")
    private Integer isDeleted;

    @Column(name = "Updated_By")
    private Integer updateUser;

    @Column(name = "Updated_On")
    private Date updatedOn;

    @Column(name = "Is_Home_State")
    private Integer isHomeState;

    @Column(name = "Row_Identifier")
    private Integer identifier;

    @Column(name = "Column_Identifier")
    private Integer columnIdentifier;
}
