package com.capspay.model.common;

import lombok.Getter;
import lombok.Setter;

import javax.persistence.*;
import java.util.Date;

@Entity
@Table(name = "Import_Errors")
@Setter
@Getter
public class ImportErrors {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "Import_Error_Id")
    private Long importErrorId;

    @Column(name = "Source_Id")
    private Long sourceId;

    @Column(name = "Source_Type")
    private String sourceType;

    @Column(name = "File_Input_Id")
    private Long fileInputId;

    @Column(name = "Category")
    private String category;

    @Column(name = "Severity")
    private String severity;

    @Column(name = "Msg")
    private String msg;

    @Column(name = "Is_Resolved")
    private Integer isResolved;

    @Column(name = "Is_Deleted")
    private Integer isDeleted;

    @Column(name = "Created_On")
    private Date createdOn;

    @Column(name = "Created_By")
    private Integer createdBy;

    @Column(name = "Updated_On")
    private Date updatedOn;

    @Column(name = "Updated_By")
    private Integer updatedBy;

    @Column(name = "Update_Count")
    private Integer updateCount;

}
