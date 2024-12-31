package com.capspay.model.batch;

import lombok.Getter;
import lombok.Setter;

import javax.persistence.*;
import java.io.Serializable;
import java.util.Date;


@Entity
@Table(name = "File_Input")
@Setter
@Getter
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

	@Override
	public String toString() {
		return "FileInput{" +
				"fileInputId=" + fileInputId +
				", batchId=" + batchId +
				", uploadFileName='" + uploadFileName + '\'' +
				", fileReferenceId='" + fileReferenceId + '\'' +
				", isReviewed=" + isReviewed +
				", fileType='" + fileType + '\'' +
				", createdOn=" + createdOn +
				", createdBy=" + createdBy +
				", updatedOn=" + updatedOn +
				", updatedBy=" + updatedBy +
				", isDeleted=" + isDeleted +
				", fileInputReceived='" + fileInputReceived + '\'' +
				", isFileUploadInProgress=" + isFileUploadInProgress +
				", isReceivedEmptyInput=" + isReceivedEmptyInput +
				", projectId=" + projectId +
				", packageTrackingId='" + packageTrackingId + '\'' +
				'}';
	}
}
