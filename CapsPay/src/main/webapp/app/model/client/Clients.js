/**
 * Clients model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.client.Clients', {
	extend : 'Ext.data.Model',
	idProperty : 'clientId',
	fields : [{
		name : 'clientId',
		type : 'int'
	}, {
		name : 'clientName',
		type : 'string'
	}, {
		name : 'clientName',
		type : 'string'
	}, {
		name : 'clientType',
		type : 'string'
	}, {
		name : 'clientTypeId',
		type : 'int'
	}, {
		name : 'trackingKeySetId',
		type : 'int'
	}, {
		name : 'departmentId',
		type : 'int'
	}, {
		name : 'amDepartment',
		type : 'string'
	}, {
		name : 'userIdPrefix',
		type : 'string'
	}, {
		name : 'timeCardSow',
		type : 'string'
	}, {
		name : 'isActive',
		type : 'int'
	}, {
		name : 'projectCount',
		type : 'int'
	}, {
		name : 'projectSpecialRuleId',
		type : 'int'
	}, {
		name : 'projectSpecialRule',
		type : 'string'
	}, {
		name : 'isSendCheckToClient',
		type : 'int'
	}, {
		name : 'waiveMp',
		type : 'int'
	}, {
		name : 'ignorePremiumOt',
		type : 'int'
	}, {
		name : 'calcFringes',
		type : 'int'
	}, {
		name : 'calcTaxes',
		type : 'int'
	}, {
		name : 'allowClientUse',
		type : 'int'
	}, {
		name : 'amCustomerNum',
		type : 'string'
	}, {
		name : 'clientCoordinatorEmail',
		type : 'string'
	}, {
		name : 'producersWeekSow',
		type : 'string'
	}, {
		name : 'inclGoldHrsInWeeklyGty',
		type : 'int'
	}, {
		name : 'useCostcodeMapping',
		type : 'int'
	}, {
		name : 'hideGrossFromProjectUser',
		type : 'int'
	}, {
		name : 'isEgnyte',
		type : 'int'
	}, {
		name : 'startOfProducersWeek',
		type : 'string',
		convert : function(v, record) {
			if (v == '1900-01-01') {
				return '';
			} else {
				return v;
			}
		}
	}, {
		name : 'unlockCommercialOccPayRates',
		type : 'int'
	}, {
		name : 'eorId',
		type : 'int'
	}, {
		name : 'clientBillingPoolId',
		type : 'int'
	}, {
		name : 'reportGroupId',
		type : 'int'
	}, {
		name : 'productLineId',
		type : 'int'
	}, {
		name : 'diskFormatId',
		type : 'int'
	}, {
		name : 'costGroupId',
		type : 'int'
	}, {
		name : 'wcGroupId',
		type : 'int'
	}, {
		name : 'homeVenue',
		type : 'string'
	}, {
		name : 'isAutoTimecardRefresh',
		type : 'int'
	}, {
		name : 'isSelfInsured',
		type : 'int'
	}, {
		name : 'originalSetupDate',
		type : 'string'
	}, {
		name : 'isUseShowMaint',
		type : 'int'
	}, {
		name : 'checkStubDetail',
		type : 'string'
	}, {
		name : 'isNoBillingCutoffs',
		type : 'int'
	}, {
		name : 'clientParentId',
		type : 'int'
	}, {
		name : 'isAllowEmployeePunch',
		type : 'int'
	}, {
		name : 'isForceSuiOnRes',
		type : 'int'
	}, {
		name : 'isForceWcOnRes',
		type : 'int'
	}, {
		name : 'isForceNoFringeCalc',
		type : 'int'
	}, {
		name : 'isNoBillFutaCr',
		type : 'int'
	}, {
		name : 'externalClientIdLen',
		type : 'int'
	}, {
		name : 'externalClientId',
		type : 'string'
	}, {
		name : 'creditTerms',
		type : 'string'
	}, {
		name : 'creditLimit',
		type : 'float'
	}, {
		name : 'createDate',
		type : 'date',
		convert : function(v, record) {
			return Ext.util.Format.date(new Date(record.data.createDate), Helper.getDefaultDateTimeFormat());
		}
	}, {
		name : 'startOfWorkPeriod',
		type : 'string',
		convert : function(v, record) {
			if (v == '1900-01-01') {
				return '';
			} else {
				return v;
			}
		}
	}, {
		name : 'invoiceCount',
		type : 'int'
	}, {
		name : 'wageBasePerClient',
		type : 'int'
	}, {
		name : 'feinNumber',
		type : 'string'
	}, {
		name : 'isSickTimeAccrual',
		type : 'int'
	}, {
		name : 'isNegativeSickTimeWarning',
		type : 'int'
	}, {
		name : 'deleted',
		type : 'int'
	}, {
		name : 'updateDatetime',
		type : 'date',
		convert : function(v, record) {
			return Ext.util.Format.date(new Date(record.data.updateDatetime), Helper.getDefaultDateTimeFormat());
		}
	}, {
		name : 'updateCount',
		type : 'int'
	}, {
		name : 'updateUser',
		type : 'int'
	}, {
		name : 'updateUserId',
		type : 'string'
	}, {
		name : 'hasOutstandingBalance',
		type : 'int'
	}, {
		name : 'ccProdCo',
		type : 'int'
	}, {
		name : 'akaName',
		type : 'string'
	}, {
		name : 'clientParent',
		type : 'string'
	},{
		name : 'payPeriodStartDate',
		type : 'string'
	},{
		name : 'payPeriodSOW',
		type : 'string'
	},{
		name : 'hasPayPeriod',
		type : 'int'
	},{
		name : 'isAICPMember',
		type : 'int'
	},{
		name : 'isOnboardedToStudioPlus',
		type : 'int'
	},{
		name : 'isVolumeBasedRebate',
		type : 'int'
	}, {
		name : 'autoInvoiceReportGroupId',
		type : 'int'
	},{
		name : 'isAutoSendInvoice',
		type : 'int'
	},{
		name : 'isOtAcrossProjects',
		type : 'int'
	}, {
		name : 'isEnabledForAutomation',
		type : 'int'
	},{
		name : 'projectCategory',
		type : 'string'
	}, {
		name : 'projectCategoryId',
		type : 'int'
	},{
		name : 'isUseNondiscretionaryPaycodes',
		type : 'int'
	},{
		name : 'clientOrgId',
		type : 'int'
	},{
		name : 'parentClientOrgId',
		type : 'int'
    },{
		name : 'isPaySheetPerTimecard',
		type : 'int'
	},{
		name : 'contractCount',
		type : 'int'
	},{
		name : 'isStandardTime',
		type : 'int'
	},{
		name : 'is111LineProducerOtApproved',
		type : 'int'
	},{
		name : 'is111MpApproved',
		type : 'int'
	}]
});