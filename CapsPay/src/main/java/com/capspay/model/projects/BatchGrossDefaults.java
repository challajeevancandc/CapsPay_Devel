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
    private Integer batchId;

    @Column(name = "Work_Start_Date")
    private Date batchWorkStartDate;

    @Column(name = "Work_End_Date ")
    private Date batchWorkEndDate;

    @Column(name = "Project_Location_Id")
    private Integer projectLocationId;

    @Column(name = "Payment_Type_Id")
    private Integer paymentTypeId;

    @Column(name = "Gross_Units")
    private BigDecimal grossUnits;

    @Column(name = "Gross_Amount")
    private BigDecimal grossAmount;

    @Column(name = "Is_Deleted")
    private Integer isDeleted;

    @Column(name = "Updated_By")
    private Integer updateUser;

    @Column(name = "Valid_From")
    private Date validFrom;

    @Column(name = "Valid_To")
    private Integer validTo;
}
