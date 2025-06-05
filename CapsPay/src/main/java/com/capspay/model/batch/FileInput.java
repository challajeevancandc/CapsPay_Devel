package com.capspay.model.batch;

import lombok.Getter;
import lombok.Setter;

import javax.persistence.*;
import java.io.Serializable;
import java.util.Date;
import lombok.ToString;


@Entity
@Table(name = "File_Input")
@Setter
@Getter
@ToString
public class FileInput implements Serializable{
	
	private static final long serialVersionUID = 1L;
	
	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "File_Input_Id")
	private Long fileInputId;

	@Column(name = "Batch_Id")
	private Long batchId;

	@Column(name = "Upload_File_Name")
	private String uploadFileName;

	@Column(name = "File_Reference_Id")
	private String fileReferenceId;

	@Column(name = "Is_Reviewed")
	private Integer  isReviewed;

	@Column(name = "File_Type")
	private String fileType;

	@Column(name= "Created_On")
	private Date createdOn;

	@Column(name = "Created_by")
	private Integer  createdBy;

	@Column(name = "Updated_On")
	private Date  updatedOn;

	@Column(name = "Updated_By")
	private Integer  updatedBy;

	@Column(name = "Is_Deleted")
	private Integer  isDeleted;

	@Column(name = "File_Input_Received")
	private String  fileInputReceived;

	@Column(name = "Is_File_Upload_In_Progress")
	private Integer  isFileUploadInProgress;

	@Column(name = "Is_Received_Empty_Input")
	private Integer  isReceivedEmptyInput;

	@Column(name = "Project_Id")
	private Integer projectId;

	@Column(name = "Package_Tracking_Id")
	private String packageTrackingId;

    @Column(name = "Work_Sheet_Name")
	private String workSheetName;

	@Column(name = "File_Format")
	private String fileFormat;

}
