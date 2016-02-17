/**
 * EmployeeType model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.eor.EorEmployeeData', {
	extend : 'Ext.data.Model',
	idProperty : 'eorEmployeeId',
	fields : [ {
		name : 'eorEmployeeId',
		type : 'int'
	}, {
		name : 'eorId',
		type : 'int'
	}, {
		name : 'ssn',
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
	//Permanent Address fields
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
	//Mailing Address fields
	{
		name : 'mailingEorEmployeeAddressId',
		type : 'string'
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
	//W4 Federal fields
	{
		name : 'eorEmployeeW4FedId',
		type : 'int'
	}, {
		name : 'filingStatus',
		type : 'string'
	}, {
		name : 'numAllowances',
		type : 'int'
	}, {
		name : 'additionalWh',
		type : 'float'
	}, {
		name : 'isFwtExempt',
		type : 'int'
	}, {
		name : 'exemptExpiry',
		type : 'string'
	}, {
		name : 'isSuiResState',
		type : 'int'
	}, {
		name : 'isSpecifySuiState',
		type : 'int'
	}, {
		name : 'suiState',
		type : 'string'
	}, {
		name : 'effectiveDate',
		type : 'string'
	}, {
		name : 'isIrsStatusLock',
		type : 'int'
	}, {
		name : 'w4FedDeleted',
		type : 'int'
	}, {
		name : 'w4FedUpdateCount',
		type : 'int'
	}, {
		name : 'w4FedUserId',
		type : 'string'
	}, {
		name : 'w4FedUpdateDatetime',
		type : 'date',
		convert : function(v, record) {
			return Ext.util.Format.date(new Date(record.data.w4FedUpdateDatetime), Helper.getDefaultDateTimeFormat());
		}
	}
	]
});