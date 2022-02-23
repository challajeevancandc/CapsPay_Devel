/**
 * EmployeeType model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.eor.EorEmployeeData', {
	extend : 'Ext.data.Model',
	idProperty : 'eorEmployeeMasterId',
	fields : [{
		name : 'eorEmployeeId',
		type : 'int'
	}, {
		name : 'eorEmployeeMasterId',
		type : 'int'
	}, {
		name : 'eorId',
		type : 'int'
	}, {
		name : 'ssn',
		type : 'string'
	}, {
		name : 'alternateEmployeeID',
		type : 'string'
	}, {
		name : 'employeeStatus',
		type : 'string'
	}, {
		name : 'termDate',
		type : 'string'
	}, {
		name : 'lastName',
		type : 'string'
	}, {
		name : 'firstName',
		type : 'string'
	}, {
		name : 'middleInitial',
		type : 'string'
	}, {
		name : 'isW9Received',
		type : 'int'
	}, {
		name : 'gender',
		type : 'string'
	}, {
		name : 'citizenStatus',
		type : 'string'
	}, {
		name : 'employeeTypeId',
		type : 'int'
	}, {
		name : 'employeeType',
		type : 'string'
	},{
		name : 'corpType',
		type : 'string'
	}, {
		name : 'eorEmployeeCorporationId',
		type : 'int'
	}, {
		name : 'isAllowFedW4Override',
		type : 'int'
	}, {
		name : 'nraExpiryDate',
		type : 'string'
	}, {
		name : 'birthDate',
		type : 'string'
	}, {
		name : 'eorHireDate',
		type : 'string'
	}, {
		name : 'ethnicity',
		type : 'string'
	}, {
		name : 'email',
		type : 'string'
	}, {
		name : 'phone1',
		type : 'string'
	}, {
		name : 'phone2',
		type : 'string'
	}, {
		name : 'isPayToAgent',
		type : 'int'
	}, {
		name : 'agentId',
		type : 'int'
	}, {
		name : 'agentName',
		type : 'string'
	}, {
		name : 'agentNum',
		type : 'string'
	}, {
		name : 'warningMessage',
		type : 'string'
	}, {
		name : 'payFrequency',
		type : 'string'
	}, {
		name : 'isExpenseOnSepCheck',
		type : 'int'
	}, {
		name : 'checkMemo',
		type : 'string'
	}, {
		name : 'homeVenue',
		type : 'string'
	}, {
		name : 'homeDivision',
		type : 'string'
	}, {
		name : 'homeDepartment',
		type : 'string'
	}, {
		name : 'clientId',
		type : 'int'
	}, {
		name : 'clientName',
		type : 'string'
	}, {
		name : 'clientHireDate',
		type : 'string'
	}, {
		name : 'rehireDate',
		type : 'string'
	}, {
		name : 'isSsnVerified',
		type : 'int'
	}, {
		name : 'deleted',
		type : 'int'
	}, {
		name : 'updateCount',
		type : 'int'
	}, {
		name : 'employeeUpdateCount',
		type : 'int'
	}, {
		name : 'updateUser',
		type : 'int'
	}, {
		name : 'userId',
		type : 'string'
	}, {
		name : 'updateDatetime',
		type : 'date',
		convert : function(v, record) {
			return Ext.util.Format.date(new Date(record.data.updateDatetime), Helper.getDefaultDateTimeFormat());
		}
	},
	// Permanent Address fields
	{
		name : 'pEorEmployeeAddressId',
		type : 'int'
	}, {
		name : 'pAddressType',
		type : 'string'
	}, {
		name : 'pEffectiveDate',
		type : 'string'
	}, {
		name : 'pAddressLine1',
		type : 'string'
	}, {
		name : 'pAddressLine2',
		type : 'string'
	}, {
		name : 'pCity',
		type : 'string'
	}, {
		name : 'pState',
		type : 'string'
	}, {
		name : 'pCountry',
		type : 'string'
	}, {
		name : 'pZip',
		type : 'string'
	}, {
		name : 'pAddressGeocode',
		type : 'string'
	}, {
		name : 'pMunicipalityCode',
		type : 'string'
	}, {
		name : 'pSchoolDistrictCode',
		type : 'string'
	}, {
		name : 'pTransitDistrictCode',
		type : 'string'
	}, {
		name : 'pIsMailingActive',
		type : 'int'
	}, {
		name : 'pDeleted',
		type : 'int'
	}, {
		name : 'pUpdateCount',
		type : 'int'
	}, {
		name : 'pUserId',
		type : 'string'
	}, {
		name : 'pUpdateDatetime',
		type : 'date',
		convert : function(v, record) {
			return Ext.util.Format.date(new Date(record.data.pUpdateDatetime), Helper.getDefaultDateTimeFormat());
		}
	},
	// Mailing Address fields
	{
		name : 'mailingEorEmployeeAddressId',
		type : 'int'
	}, {
		name : 'mailingAddressType',
		type : 'string'
	}, {
		name : 'mailingEffectiveDate',
		type : 'string'
	}, {
		name : 'mailingAddressLine1',
		type : 'string'
	}, {
		name : 'mailingAddressLine2',
		type : 'string'
	}, {
		name : 'mailingCity',
		type : 'string'
	}, {
		name : 'mailingState',
		type : 'string'
	}, {
		name : 'mailingCountry',
		type : 'string'
	}, {
		name : 'mailingZip',
		type : 'string'
	}, {
		name : 'mailingAddressGeocode',
		type : 'string'
	}, {
		name : 'mailingMunicipalityCode',
		type : 'string'
	}, {
		name : 'mailingSchoolDistrictCode',
		type : 'string'
	}, {
		name : 'mailingTransitDistrictCode',
		type : 'string'
	}, {
		name : 'mailingIsMailingActive',
		type : 'int'
	}, {
		name : 'mailingDeleted',
		type : 'int'
	}, {
		name : 'mailingUpdateCount',
		type : 'int'
	}, {
		name : 'mailingUserId',
		type : 'string'
	}, {
		name : 'mailingUpdateDatetime',
		type : 'date',
		convert : function(v, record) {
			return Ext.util.Format.date(new Date(record.data.mailingUpdateDatetime), Helper.getDefaultDateTimeFormat());
		}
	},
	// W4 Federal fields
	{
		name : 'eorEmployeeW4FederalId',
		type : 'int'
	}, {
		name : 'w4FederalFilingStatus',
		type : 'string'
	}, {
		name : 'w4FederalNumAllowances',
		type : 'int'
	}, {
		name : 'w4FederalAdditionalWh',
		type : 'float'
	}, {
		name : 'w4FederalIsFwtExempt',
		type : 'int'
	}, {
		name : 'w4FederalExemptExpiry',
		type : 'string'
	}, {
		name : 'w4FederalIsSuiResState',
		type : 'int'
	}, {
		name : 'w4FederalIsSpecifySuiState',
		type : 'int'
	}, {
		name : 'w4FederalSuiState',
		type : 'string'
	}, {
		name : 'w4FederalEffectiveDate',
		type : 'string'
	}, {
		name : 'w4FederalDeleted',
		type : 'int'
	}, {
		name : 'w4FederalUpdateCount',
		type : 'int'
	}, {
		name : 'w4FederalUserId',
		type : 'string'
	}, {
		name : 'w4FederalUpdateDatetime',
		type : 'date',
		convert : function(v, record) {
			return Ext.util.Format.date(new Date(record.data.w4FederalUpdateDatetime), Helper.getDefaultDateTimeFormat());
		}
	},
	//Current W4 Federal fields
	{
		name : 'eorEmployeeCurrentW4FederalId',
		type : 'int'
	}, {
		name : 'currentW4FederalFilingStatus',
		type : 'string'
	}, {
		name : 'currentW4FederalExtraWithholding',
		type : 'float'
	}, {
		name : 'currentW4FederalIsMultipleJobs',
		type : 'int'
	}, {
		name : 'currentW4FederalDependentAmounts',
		type : 'float'
	}, {
		name : 'currentW4FederalOtherIncome',
		type : 'float'
	}, {
		name : 'currentW4FederalDeductions',
		type : 'float'
	}, {
		name : 'currentW4FederalJobPensionTotal',
		type : 'float'
	},{
		name : 'currentW4FederalIsFwtExempt',
		type : 'int'
	}, {
		name : 'currentW4FederalExemptExpiry',
		type : 'string'
	}, {
		name : 'currentW4FederalIsSuiResState',
		type : 'int'
	}, {
		name : 'currentW4FederalIsSpecifySuiState',
		type : 'int'
	}, {
		name : 'currentW4FederalSuiState',
		type : 'string'
	}, {
		name : 'currentW4FederalEffectiveDate',
		type : 'string'
	}, {
		name : 'currentW4FederalIsIrsStatusLock',
		type : 'int'
	}, {
		name : 'currentW4FederalDeleted',
		type : 'int'
	}, {
		name : 'currentW4FederalUpdateCount',
		type : 'int'
	}, {
		name : 'currentW4FederalUserId',
		type : 'string'
	}, {
		name : 'currentW4FederalUpdateDatetime',
		type : 'date',
		convert : function(v, record) {
			return Ext.util.Format.date(new Date(record.data.w4FederalUpdateDatetime), Helper.getDefaultDateTimeFormat());
		}
	}, {
		name : 'isDirectDeposit',
		type : 'int'
	}, {
		name : 'isEmployeePaid',
		type : 'int'
	}, {
		name : 'isCompletedI9Received',
		type : 'int'
	}, {
		name : 'clientEmployeeAlternateID',
		type : 'int'
	}, {
		name : 'includeGTLIncomeInFIT',
		type : 'int'
	}, {
		name : 'lastW9VerifiedDate',
		type : 'string'
	}, {
		name : 'paystubNotificationOptIn',
		type : 'int'
	},
	//Letter of Indemnification (LOI) fields
	{
		name : 'isLOIReceived',
		type : 'int'
	}, {
		name : 'isLOIReceivedDate',
		type : 'string'
	}, {
		name : 'isLOIExpiryDate',
		type : 'string'
	}, {
		name : 'loiUserId',
		type : 'string'
	}, {
		name : 'loiUpdateDatetime',
		type : 'date',
		convert : function(v, record) {
			return Ext.util.Format.date(new Date(record.data.loiUpdateDatetime), Helper.getDefaultDateTimeFormat());
		}
	}]
});