/**
 * client - Projects model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.client.Projects', {
	extend : 'Ext.data.Model',
	idProperty : 'projectId',
	fields : [{
		name : 'projectId',
		type : 'int'
	}, {
		name : 'clientId',
		type : 'int'
	}, {
		name : 'trackingKeySetId',
		type : 'int'
	}, {
		name : 'reportGroupId',
		type : 'int'
	}, {
		name : 'clientProductionJobNumberId',
		type : 'int'
	}, {
		name : 'clientBillingContactId',
		type : 'int'
	}, {
		name : 'wcGroupId',
		type : 'int'
	}, {
		name : 'costGroupId',
		type : 'int'
	}, {
		name : 'projectName',
		type : 'string'
	}, {
		name : 'jobNumber',
		type : 'string'
	}, {
		name : 'signatoryNumber',
		type : 'string'
	}, {
		name : 'contactName',
		type : 'string'
	}, {
		name : 'description',
		type : 'string'
	}, {
		name : 'contactPhone',
		type : 'string'
	}, {
		name : 'contactEmail',
		type : 'string'
	}, {
		name : 'contractTypeId',
		type : 'int'
	}, {
		name : 'contractType',
		type : 'string'
	}, {
		name : 'budgetTypeId',
		type : 'int'
	}, {
		name : 'budget',
		type : 'string'
	}, {
		name : 'projectCategoryId',
		type : 'int'
	}, {
		name : 'projectCategory',
		type : 'string'
	}, {
		name : 'projectSpecialRuleId',
		type : 'int'
	}, {
		name : 'projectSpecialRule',
		type : 'string'
	}, {
		name : 'startOfProducersWeek',
		type : 'string'
	}, {
		name : 'principalPhotoStartDate',
		type : 'string'
	}, {
		name : 'isUseFrenchHours',
		type : 'int'
	}, {
		name : 'isAllowWalkingMeals',
		type : 'int'
	}, {
		name : 'isOptionToWaiveMP',
		type : 'int'
	}, {
		name : 'isWaiveMP',
		type : 'int'
	}, {
		name : 'isIgnorePremiumOT',
		type : 'int'
	}, {
		name : 'isTravelAtOTpremiumRate',
		type : 'int'
	}, {
		name : 'isForceZeroScale',
		type : 'int'
	}, {
		name : 'amJobNumber',
		type : 'int'
	}, {
		name : 'hireLocationId',
		type : 'int'
	}, {
		name : 'workersCompensationTypeCode',
		type : 'string'
	}, {
		name : 'isAllowPayBelowScale',
		type : 'int'
	}, {
		name : 'isUseCostCodeMapping',
		type : 'int'
	}, {
		name : 'departmentId',
		type : 'int'
	}, {
		name : 'amDepartment',
		type : 'string'
	}, {
		name : 'defaultWorkZone',
		type : 'string'
	}, {
		name : 'isDefaultOnProd',
		type : 'int'
	}, {
		name : 'defaultTimeIn',
		type : 'float'
	}, {
		name : 'defaultTimeM1Out',
		type : 'float'
	}, {
		name : 'defaultTimeM1In',
		type : 'float'
	}, {
		name : 'defaultTimeOut',
		type : 'float'
	}, {
		name : 'defaultTK1Value',
		type : 'string'
	}, {
		name : 'defaultTK2Value',
		type : 'string'
	}, {
		name : 'defaultTK3Value',
		type : 'string'
	}, {
		name : 'defaultTK4Value',
		type : 'string'
	}, {
		name : 'defaultTK5Value',
		type : 'string'
	}, {
		name : 'defaultTK6Value',
		type : 'string'
	}, {
		name : 'defaultTK7Value',
		type : 'string'
	}, {
		name : 'defaultTK8Value',
		type : 'string'
	}, {
		name : 'defaultTK9Value',
		type : 'string'
	}, {
		name : 'defaultTK10Value',
		type : 'string'
	}, {
		name : 'isAllowClientUse',
		type : 'int'
	}, {
		name : 'isDefaultSUIOnResident',
		type : 'int'
	}, {
		name : 'isDefaultWCOnResident',
		type : 'int'
	}, {
		name : 'isNoBillingCutOffs',
		type : 'int'
	}, {
		name : 'isSendCheckToClient',
		type : 'int'
	}, {
		name : 'checkStubDetail',
		type : 'string'
	}, {
		name : 'isEmailReportsToClient',
		type : 'int'
	}, {
		name : 'isZipReports',
		type : 'int'
	}, {
		name : 'isCalculateFlatPercent',
		type : 'int'
	}, {
		name : 'isActive',
		type : 'int',
		convert : function(value) {
			return value == 1 ? "Active" : "Inactive";
		}
	}, {
		name : 'isInternalUse',
		type : 'int'
	}, {
		name : 'isSession',
		type : 'int'
	}, {
		name : 'isCFWTExempt',
		type : 'int'
	}, {
		name : 'isSickTimeAccrual',
		type : 'int'
	}, {
		name : 'creditTerms',
		type : 'string'
	}, {
		name : 'diskFormatId',
		type : 'int'
	}, {
		name : 'productLineId',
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
		name : 'updateDatetime',
		type : 'date',
		convert : function(v, record) {
			return Ext.util.Format.date(new Date(record.data.updateDatetime), Helper.getDefaultDateTimeFormat());
		}
	}, {
		name : 'projectUserId',
		type : 'string'
	}, {
		name : 'userId',
		type : 'string'
	}, {
		name : 'numberOfBatches',
		type : 'string'
	}, {
		name : 'projectLocationId1',
		type : 'int'
	}, {
		name : 'locationId1',
		type : 'int'
	}, {
		name : 'locationState1',
		type : 'string'
	}, {
		name : 'locationZip1',
		type : 'string'
	}, {
		name : 'locationGeocode1',
		type : 'string'
	}, {
		name : 'projectLocationId2',
		type : 'int'
	}, {
		name : 'locationId2',
		type : 'int'
	}, {
		name : 'locationState2',
		type : 'string'
	}, {
		name : 'locationZip2',
		type : 'string'
	}, {
		name : 'locationGeocode2',
		type : 'string'
	}, {
		name : 'projectLocationId3',
		type : 'int'
	}, {
		name : 'locationId3',
		type : 'int'
	}, {
		name : 'locationState3',
		type : 'string'
	}, {
		name : 'locationZip3',
		type : 'string'
	}, {
		name : 'locationGeocode3',
		type : 'string'
	}, {
		name : 'projectLocationId4',
		type : 'int'
	}, {
		name : 'locationId4',
		type : 'int'
	}, {
		name : 'locationState4',
		type : 'string'
	}, {
		name : 'locationZip4',
		type : 'string'
	}, {
		name : 'locationGeocode4',
		type : 'string'
	}, {
		name : 'userIdPrefix',
		type : 'string'
	}, {
		name : 'clientName',
		type : 'string'
	}, {
		name : 'isExternalUser',
		type : 'int'
	}, {
		name : 'garnishmentWorkWeek',
		type : 'int'
	}, {
		name : 'isPL1InUse',
		type : 'int'
	}, {
		name : 'isPL2InUse',
		type : 'int'
	}, {
		name : 'isPL3InUse',
		type : 'int'
	}, {
		name : 'isPL4InUse',
		type : 'int'
	}, {
		name : 'isAllowSpecialCharacterTKValues',
		type : 'int'
	}, {
		name : 'ccProjectNumber',
		type : 'string'
	}, {
		name : 'isExcludeFromWCompValidation',
		type : 'int'
	}, {
		name : 'isOnboardedToStudioPlus',
		type : 'int'
	}, {
		name : 'isWhiteListedInIPCP',
		type : 'int'
	}, {
		name : 'ipcpAssessmentType',
		type : 'int'
	}, {
	    name : 'isUseNondiscretionaryPaycodes',
		type : 'int'
	}, {
		name : 'tenantId',
		type : 'int'
	}, {
		name : 'source',
		type : 'string'
	}, {
		name : 'isPaySheetPerTimecard',
		type : 'int'
	}, {
		name : 'estimatedWrapDate',
		type : 'string'
	}, {
		name : 'startDate',
		type : 'string'
	}, {
		name : 'projectEndDate',
		type : 'string'
	}, {
		name : 'isStandardTime',
		type : 'int'
	}, {
		name : 'is111LineProducerOtApproved',
		type : 'int'
	}, {
		name : 'is111MpApproved',
		type : 'int'
	}]
});