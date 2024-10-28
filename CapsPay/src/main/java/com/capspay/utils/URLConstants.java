package com.capspay.utils;

public interface URLConstants {
	
	String BASE_URL = "";
	//https://api.dev.fmsplus.castandcrew.com/
	String IS_TENANT_URL = "/api/services/app/Account/IsTenantAvailable";
	
	String AUTHENTICATE_URL = "/api/TokenAuth/Authenticate";
	
	String UPLOAD_FILE_URL = "/api/services/app/FileAppServices/UploadSimpleFile"+"?fileSource=1";
	
	String UPLOAD_CHECK_URL = "/api/services/app/FileAppServices/UploadSimpleFileForCapsPayCheck"+"?fileSource=1";
	
	String UPLOAD_INVOICE_URL = "/api/services/app/FileAppServices/UploadSimpleFileForCapsPayInvoice"+"?fileSource=1"; 
	
	String CREATE_UPDATE_ORG_URL = "/api/services/app/OrganizationUnit/CreateOrUpdateOrganizationUnit";
	
	String ADD_USER_TO_ORG = "/api/services/app/OrganizationUnit/AddUsersToOrganizationUnit";
	
	String REPORT_REGENERATE_URL = "/CapsPay/gtnController/generateReports ";
	
	String TEMPLATE_METADATA_URL = "/api/services/app/AssetFields/GetTemplateAssetFields";
	
	String GET_METADATA_URL="/api/services/app/AssetFields/GetTemplateAssetFields";
	
	String GET_PRE_SIGNED_URL="/api/services/app/FileAppServices/GetPreSignedUrl";
	
	String REPLACE_FILE_URL = "/api/services/app/FileAppServices/ReplaceFile";
	
	String GET_NEWFILE_PRE_SIGNED_URL = "/api/services/app/FileAppServices/GetPresignedURLToUploadFiles";
	
	String GET_PRE_SIGNED_URL_FOR_CHECK = "/api/services/app/FileAppServices/GetPresignedURLForCapsPayCheck";
	
	String GET_PRE_SIGNED_URL_FOR_INVOICE = "/api/services/app/FileAppServices/GetPresignedURLForCapsPayInvoice";
	
	String GET_ORG_LIST_BY_EXTERNAL_ID="/api/services/app/OrganizationUnit/GetOrganizationUnitsByExternalId";
	
	String GET_IPCP_PRE_SIGNED_URL="/api/services/app/IncomingFileDetails/GetPresignedUrl";
	
	String SEND_BATCH_TIMECARDS_TO_IPCP ="/api/services/app/CapsPay/SubmitTimecardForVerification";
	
	String UPDATE_PROJECT_WHITELISTING_ON_IPCP = "/api/services/app/Projects/CreateOrEdit";
	
	String CANCELLATION_CALL_FOR_IPCP="/api/services/app/IncomingFileDetails/ReOpenBatchInCapsPay";
	
	String EMPLOYEE_CHECK_IMG_INFO = "/api/services/app/EmployeeAppServices/GetEmployeeCheckImageInfo";
	String UPLOAD_PRINTED_CHECKS_URL ="/api/services/app/FileAppServices/UploadSimpleFileForCapsPayPintedChecks";
	String GET_PRE_SIGNED_URL_FOR_PRINTED_CHECKS = "/api/services/app/FileAppServices/GetPresignedURLForCapsPayPintedChecks";
	
	String UPLOAD_PAYROLLBACKUP_FILES_URL ="/api/services/app/FileAppServices/UploadSimpleFileForCapsPayrollBackup";
	
	String GET_PRE_SIGNED_URL_FOR_PAYROLLBACKUP = "/api/services/app/FileAppServices/GetPresignedUrlForCapsPayrollBackup";
	String MW_LOGIN_URL = "/MediaWeb/api/Login";
	String MW_Bank_URL = "/MediaWeb/api/Bank/Lookup?showNumber=PRESI&companyId=1&currencyId=1";
	
	String INVOICE_PACKET_EMAIL_PATH = "/mnt/fsx/capswin/ClientAutoSendInvoiceReports/";

	String GET_ORG_LIST="/api/services/app/OrganizationUnit/GetOrganizationUnits";

	String GET_CHILD_ORG_LIST_BY_PARENTID="/api/services/app/OrganizationUnit/GetOrganizationUnitsByParentId";

	String DELETE_ORGANIZATION_BY_ORG_ID ="/api/services/app/OrganizationUnit/DeleteOrganizationUnitByID";
}
