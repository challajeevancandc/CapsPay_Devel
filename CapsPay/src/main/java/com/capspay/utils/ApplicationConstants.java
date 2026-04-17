package com.capspay.utils;

import org.apache.commons.lang3.StringUtils;

import java.math.BigDecimal;
import java.nio.charset.Charset;

/**
 * This class is used to get Application Constants
 * 
 * @author kshahu
 * 
 */
public class ApplicationConstants {

	public static final boolean SUCCESS = true;
	public static final boolean FAILURE = false;
	public static final String FAILED_MSG = "Server error occurred.";
	public static final String SAVE_MSG = "Saved successfully.";
	public static final String DELETE_MSG = "Deleted successfully.";
	public static final String UPDATE_MSG = "Updated successfully.";
	public static final String STATUS_CODE = "Ok";
	public static final String COPY = "-Copy";
	public static final String EFFECTIVE_DATE = "2008-01-01";
	public static final String STATUS_OPEN = "Open";
	
	public static final String STR_COMMA = ",";
	public static final String STR_PERIOD = ".";
	public static final String STR_COMMA_SPACE = ", ";
	public static final String EMPTY_STRING = "";
	public static final String EMPTY_SPACE = " ";
	public static final String HYPHEN = "-";
	public static final String PERCENT = "%";
	public static final String NULL = "null";
	public static final String UNDER_SCORE = "_";

	public static final String EMPTY_SOURCE = StringUtils.EMPTY;
	
	public static final String CONCURRENCY_ERROR = "Some other user modified the data, Please refresh and save again.";
	public static final String CANNOT_DELETE_OCCUPATION_MSG = "This Schedule Occupation is in use and cannot be deleted";
	public static final String CANNOT_DELETE_SCHEDULE_MSG = "Cannot remove schedule - it is in use in batch ";
	
	// token based security
	public static final String SECURED_TOKEN = "securedToken";
	public static final String UN_AUTHORISED_USER = "Unauthorized access.";
	public static final String SESSOIN_TIME_OUT = "Your session is expired/timeout. Please login again.";
	
	// Login message
	public static final String ACCOUNT_LOCKED = "Your account has been locked.  Please contact a system administrator, or the account will automatically unlock in 30 minutes";
	public static final String OTP_EXPIRED = "Your one time password is expired. Please contact system administrator.";
	public static final String PWD_EXPIRED = "Your Passowrd is expired. Please change the password.";
	public static final String PWD_HISTORY_ERROR = "The new password must be unique over the last 10 passwords.";
	public static final String INVALID_CREDENTIALS = "Invalid username or password";
	public static final String INVALID_SERVER_LOGIN = "Invalid server environment. Please contact CapsPay";
	public static final String INTERNAL_ERROR = "Internal server error";
	public static final String ADMIN = "Admin";
	
	public static final String OTP = "One Time Password";
	public static final String SUBJECT = "User login details";
	public static final String FROM_ADDRESS = "CapsPay_System <capspay@capspayroll.com>";
	
	public static final String ERROR = "E";
	public static final String WARNING = "W";

	public static final BigDecimal NINTY_NINE = new BigDecimal("99");
	
	public static final String STR_NONE = "NONE";
	
	public static final String DATE_FORMAT = "yyyy-MM-dd";
	
	public static final String MAKEUP = "MAKEUP";
	public static final String WIG = "WIG";
	public static final String SNOW = "SNOW";
	public static final String SMOKE = "SMOKE";
	public static final String DUST = "DUST";
	public static final String WET = "WET";
	public static final String BUMP = "BUMP";
	public static final String ALLOW = "ALLOW";
	public static final String ADJUST = "ADJUST";
	public static final String ADDSPOT = "ADDSPOT";
	public static final String INTEG = "INTEG";
	public static final String FOREIGN = "FOREIGN";
	
	public static final String PHOTODBL = "PHOTODBL";
	public static final String STR_ZERO = "0";
	public static final String HRC = "HRC";
	public static final String PROJEMP = "PROJEMP";
	public static final String ONEDAYSAG = "1DSAG";
	public static final String CREW = "CREW";
	public static final String MATCH = "MATCH";
	public static final String CLEMP = "CL_EMP";
	public static final String US_ZIP_REGEX = "^[0-9]{5}(?:-[0-9]{4})?$";
	public static final String TOKEN_TIME = "TOKEN_TIME";
	public static final String TK_SEPERATOR="#PWD#";
	public static final String INVALID_USER = "User not found";
	public static final String USER_INFO = "USER_INFO";
	public static final String SECURITY_ROLE = "Security";
	public static final Integer FLAT_8_PERCENTAGE = 8;
	public static final String  CAPS_FILE="CAPS_FILE";
	public static final String  CREDIT_TYPE_FULL="full";
	public static final String  CREDIT_TYPE_DIFFERENCE="difference";
	public static final String  CREDIT_TYPE_ALL="all";
	public static final String  CREDIT_TYPE_NONE="none";
	public static final String FORGOT_PWD_MESSAGE="We have sent you an email to your registered email Id";
	public static final String QUEUE_TYPE_GTN="GTN";
	public static final String QUEUE_TYPE_CHKPRINT="CHKPRINT";
	public static final String QUEUE_TYPE_INVOICE="INVOICE";
	public static final String QUEUE_TYPE_RERUNGTN="RERUNGTN";
	public static final String QUEUE_TYPE_RPT="RPT";
	public static final String QUEUE_TYPE_TIMECARD="TIMECARD";

	public static final String HOME_PLAN_CONTRACT="Employee was paid under home plan contract before for this union, please verify the contract";
	public static final String ETC_DB_ERROR="Unable to Connect ETC server";
	public static final String FUNDS_RECIEVED="Funds Recieved through AR";
	public static final String BATCH_ENTRY="BATCH_ENTRY";
	public static final String CLIENT_BATCH_ENTRY="CLIENT_BATCH_ENTRY";
	public static final String INVOICE="INVOICE";
	public static final String ALL="ALL";
	public static final String CONSOLIDATE_LIVE_CHECKS_VALIDATION="Both batches should have same check option when consolidating";
	public static final String SOH_VALIDATION_IF_MIN_WAGE_NOTAVAILABLE="The selected location does not have a Minimum wage setup, it can use state minimum wage if state minimum wage not available it will use Federal minimum wage";

	public static final String QUEUE_MESSAGE_ATTRIBUTE="queue_type";
	public static final String QUEUE_MESSAGE_ATTRIBUTE_INVGRP="inv_grp";
	public static final String QUEUE_MESSAGE_ATTRIBUTE_PAIDGROSS="paig_gross";
	public static final String QUEUE_LOG_STATUS_NEW="NEW";
	public static final String QUEUE_LOG_STATUS_DELETE="DELETE";
	public static final String QUEUE_LOG_STATUS_DUPLICATE="DUPLICATE";
	public static final String STUDIO_PLUS_CLIENT_PREFIX="\\|";
	public static final String STUDIO_PLUS_CLIENT_PREFIX_RAW="|";
	public static final String STUDIO_PLUS_CATEGORY="Payroll File";
	public static final String FMS_DUPLICATE_OR_ERROR="Two units with same name can not be created in same level";
	public static final String CRYPTO_ALGORITHM_AES = "AES";
	public static final String SFTP_HOST_KEY="StrictHostKeyChecking";
	public static final String STUDIO_PLUS_INVOICE_TYPE_AUDIT = "Audit";
	public static final String STUDIO_PLUS_INVOICE_TYPE_NORMAL = "Normal";
	public static final String AUTOMATION = "Automation Ingestion";
	public static final String QUEUE_MESSAGE_ATTRIBUTE_PROJECT="project";
	public static final String QUEUE_MESSAGE_ATTRIBUTE_PACKAGE_ID="package_tracking_id";
	public static final String DD_BANK_NAME_RANGE="Fail,'Bank Name' should not exceed 78 characters";
	public static final String DD_ORDER_OF_PAYMENTS="Fail, CapsPay can not allow to save more than 3 order of payments";
	public static final String BatchING_Status_Error="Status Entered is not either valid or existing";
	public static final String BatchING_Params_NULL="Either BatchId or PackageTrackingId is null or empty";
	public static final String BatchING_Not_Exist="Batch does not exist";
	public static final String BatchING_Success_Status="Batch Status updated successfully";
	public static final String STUDIO_PLUS_CATEGORY_REVIEW="Client Uploads";
	public static final String STUDIO_PLUS_INVOICE_TYPE_CLIENT_UPLOAD="clientUploads";
	public static final String HVIBEENPWNED="https://api.pwnedpasswords.com/range/";
	public static final String HVIBEENPWNED_STRONG = "STRONG";
	public static final String HVIBEENPWNED_WEAK = "WEAK";
	public static final String IHVBEENPWNED = "Password is not strong enough, please use strong password.";
	public static final String TJTR="TJ_Timecard_Review";
	public static final String AIR="Automation_Ingestion_Report";
	public static final String INVALIDUSERACCESS = "Unauthorized User Access";
	public static final String EOR_TAB="EOR";
	public static final String SW4_TAB="SW4";
	public static final String DED_TAB="DED";
	public static final String DD_TAB="DD";
	public static final String GRNT_TAB="GRNT";
	public static final String TF_TAB="TF";	
	public static final String NOTE_TAB="NOTE";
	public static final String Inactivating_DD="Direct Deposits Inactivated";
	public static final String Invalid_SSN="SSN does not exist or invalid";
	public static final String Invalid_Input_For_W2Paperless="Invalid input for w2PaperlessOptIn";
	public static final String Empty_UserId="User Id can not be null/empty";
	public static final String Empty_SSN	="SSN can not be null/empty";
	public static final String EmptyCorpDetails = "Corporation details can not be empty or null";
	public static final String EmptySource = "Source can not be empty or null";
	public static final String Empty_EorId = "EorId can not be empty or null";
	public static final String Invalid_Bank_Account_Number = "BankAccount Number is Invalid";
	public static final String EOR_EMPLOYEE_NOTFOUND=" EOR Employee with the combination ssn,eorId and employeeTypeId doesn't exist";
	public static final String Empty_EmployeeTypeID="EmployeeTypeId can not be empty or null";
	public static final String EOR_MASTERID_NOTMATCHING="MasterId is not matching with the combination ssn,eorId and employeeTypeId";
	public static final String EOR_EMPLOYEEID_NOTMATCHING="EmployeeId is not matching with the combination ssn,eorId and employeeTypeId";
	public static final String ExcludePwd = "Password should not contain Organization name";
	public static final String CORPSTATEID_DUPLICATE  = "Corporation State can not be duplicated";
	public static final String RECORDS_DELETED="Records Deleted  Successfully";	
	public static final String I9FORM_EMPTY="I9 Information Is Mandatory To Create New Employee";
	public static final String Valid_Name_Pattern="[^a-zA-Z0-9'_,.\\-\\s]";
	public static final String Filename_Empty = "Filename can not be empty or null";
	public static final String Validated_Filename_Empty = "Filename must contains Aphabates or Numbers ";
	public static final String EorId_validation = "Please provide either eorId or projectId";
	public static final String EorId_NULL_BY_ProjectId = "eorId is not found by projectId";
	public static final String LOI_Recieved_NULL = "Please provide isLOIReceivedDate when isLOIReceived checked";

	public static final String Invalid_Project_Name = "Project Name should only contain Aphabates and Numbers along with Hyphen(-),Underscore( _ ) & SPACE";
	public static final String Empty_Name= " Name can not be empty or null";
	public static final String Project_Name_Pattern="[^a-zA-Z0-9_\\-\\s]";
	public static final String ProjectORGID_Null="Unable to find Project Organization Id";
	
	public static final String ExternalUserDeletion = "Record can not be deleted for external User";
	public static final String job_Num_REGEX="^[a-z\\\\sA-Z0-9_&;.:'\\\\\\\\-]*$";
	public static final String Us_Email_REGEX="^[a-zA-Z0-9._-]+@[a-zA-Z0-9.-]+\\.[a-zA-Z]{2,20}([,]([a-zA-Z0-9._-]+@[a-zA-Z0-9.-]+\\.[a-zA-Z]{2,20}))*$";
	public static final String PhoneNumber_REGEX="^[0-9]{8,15}";
	public static final Integer ClProject_AllowDuplicateJobNumbers = 368;
	public static final String CapsPayOneSource = "CapsPayOne";
	public static final String ACTIVEtoDRAFT="Employee can not be saved from Active to Draft";
	public static final String MODIFY_DRAFT="Draft Employee can not be modified";
	public static final String INVALID_EMPLOYEETYPEID="Only W2 Employee type is allowed to create Draft Employee";
	public static final String EOR_EMPLOYEE_FOUND=" EOR Employee with the combination ssn,eorId and employeeTypeId already exists";
	public static final String invalidDateFormat = "EstimatedWrapDate should be in 'yyyy-MM-dd' format";
	public static final String Source = "S";
	public static final String Default = "D";
	public static final String INVALID_REQUEST = "Invalid Request";

	public static final String tcReportName = "caps_tc_batch";
	public static final String TC_MULTIPLE_BATCHES_REPORTNAME = "caps_tc_batch_multiple_inputs";

	public static final String QUEUE_TYPE_PAIDGROSS="HTGPAIDGROSS";

	public static final String CIRCULAR_REFERENCE_ERROR_MESSAGE = "Circular Parent can not be given, ";

	public static final String CHECK_DED_IN_USE = "This deduction is in use and cannot be deleted";

	public static final String GEOCODE_ADDRESS_VALIDATION = "Not able to geocode address. Please verify";

	public static final String HOUR_TIME_SECOUND_FORMATE = "MM/dd/yyyy HH:mm:ss.SSS";

	public static final String TTCO_USER = "TTCOUSER";
	public static final Integer	EXTRAS_CONTRACT_TYPE_ID = 7;

	public static final String QUEUE_TYPE_SUBMIT_REPORT = "SUBMITREPORT";

	public static final String QUEUE_MESSAGE_ATTRIBUTE_SUBMITREPORT = "submit_report";

	public static final String CREATE_I9_EMPLOYEE = "CREATE_I9_EMPLOYEE";
	public static final String CREATE_W4_EMPLOYEE = "CREATE_W4_EMPLOYEE";
	public static final String CREATE_W9_EMPLOYEE = "CREATE_W9_EMPLOYEE";
	public static final String UPDATE_I9_EMPLOYEE = "UPDATE_I9_EMPLOYEE";
	public static final String UPDATE_W4_EMPLOYEE = "UPDATE_W4_EMPLOYEE";
	public static final String UPDATE_W9_EMPLOYEE = "UPDATE_W9_EMPLOYEE";
	public static final String DD_BY_FORM = "DD_BY_FORM";
	public static final Long FMS_EXTERNAL_APP_PROPERTY_ID = 2L;
	public static final String BatchING_Failure_Status="The batch status update process failed.";
	public static final String QUEUE_TYPE_EXTERNAL_REQUEST = "EXTERNALREQUEST";
	public static final String QUEUE_MESSAGE_ATTRIBUTE_EXTERNALREQUEST = "external_request";
	public static final String TIMECARD_REVIEW = "TIMECARD_REVIEW";
	public static final String VAR_EXPORT_DIR = "/var/export_dir";
	public static final String UPLOAD_TO_FMS = "uploadToFMS";
	public static final String FILE_TYPE_EXCEL_BATCH= "EXCEL_BATCH";
	public static final String FILE_TYPE_EXCEL_TIMECARD = "EXCEL_TIMECARD";

	public static final String IMPORT_EXCEPTION_REPORT_EMAIL = "IMPORT_EXCEPTION_REPORT_EMAIL";

	public static final String FILE_TYPE_EXCEL_IMPORTS= "EXCEL_IMPORTS";
	public static final String EMPLOYEE_STATUS_CHECK = "Employee with 'Active' status cannot be updated with 'Draft' or 'Pending'";
	public static final String EMAIL_DELETE_DD_NOTIFICATION = "EMAIL_DELETE_DD_NOTIFICATION";

	// Common vacation identifiers
	public static final String VACATION = "VACATION";
	public static final String VAC = "VAC";
	// Known vacation pay type patterns
	public static final String FR_VAC = "FR-VAC";
	public static final String VAC_DASH = "-VAC";
	public static final String VAC_UNDERSCORE = "_VAC";

	public static final	String TRAVEL_PAY_TYPE_CODE = "TRVD";
	// Error message for Zero Net Check validation
	public static final String ZERO_NET_CHECK_PRETAX_ERROR = "Zero Net Check cannot be enabled for employees with Pretax 401(k) or Pretax insurance (S125) deductions.";

	public static final int REPORT_TIMEOUT_MILLISECONDS = 1500000;
	public static final int REPORT_TIMEOUT_SECONDS = 1500;
}