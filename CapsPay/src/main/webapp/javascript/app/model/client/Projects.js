/**
 * client - Projects model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.client.Projects', {
	extend : 'Ext.data.Model',
	idProperty : 'projectId',
	fields : [
			{
				name : 'projectId',
				type : 'int'
			},
			{
				name : 'clientId',
				type : 'int'
			},
			{
				name : 'trackingKeySetId',
				type : 'int'
			},
			{
				name : 'reportGroupId',
				type : 'int'
			},
			{
				name : 'clientProdJobNumberId',
				type : 'int'
			},
			{
				name : 'clientBillingContactId',
				type : 'int'
			},
			{
				name : 'wcGroupId',
				type : 'int'
			},
			{
				name : 'costGroupId',
				type : 'int'
			},
			{
				name : 'projectName',
				type : 'string'
			},
			{
				name : 'jobNumber',
				type : 'string'
			},
			{
				name : 'signatoryNumber',
				type : 'string'
			},
			{
				name : 'contactName',
				type : 'string'
			},
			{
				name : 'description',
				type : 'string'
			},
			{
				name : 'contactPhone',
				type : 'string'
			},
			{
				name : 'contactEmail',
				type : 'string'
			},
			{
				name : 'contractType',
				type : 'string'
			},
			{
				name : 'budget',
				type : 'string'
			},
			{
				name : 'projectCategory',
				type : 'string'
			},
			{
				name : 'projectSpecialRule',
				type : 'string'
			},
			{
				name : 'startOfProducersWeek',
				type : 'string'
			},
			{
				name : 'principalPhotoStartDate',
				type : 'string'
			},
			{
				name : 'useFrenchHours',
				type : 'int'
			},
			{
				name : 'allowWalkingMeals',
				type : 'int'
			},
			{
				name : 'optionToWaiveMp',
				type : 'string'
			},
			{
				name : 'waiveMp',
				type : 'string'
			},
			{
				name : 'ignorePremiumOt',
				type : 'int'
			},
			{
				name : 'travelAtOtPremRate',
				type : 'string'
			},
			{
				name : 'forceZeroScale',
				type : 'string'
			},
			{
				name : 'amJobNumber',
				type : 'string'
			},
			{
				name : 'unionJurisdictionId',
				type : 'int'
			},
			{
				name : 'wcompTypeCode',
				type : 'string'
			},
			{
				name : 'allowPayBelowScale',
				type : 'int'
			},
			{
				name : 'useCostcodeMapping',
				type : 'int'
			},
			{
				name : 'amDept',
				type : 'string'
			},
			{
				name : 'workZone',
				type : 'string'
			},
			{
				name : 'defaultOnProd',
				type : 'string'
			},
			{
				name : 'defaultTimeIn',
				type : 'string'
			},
			{
				name : 'defaultTimeM1Out',
				type : 'string'
			},
			{
				name : 'defaultTimeM1In',
				type : 'string'
			},
			{
				name : 'defaultTimeOut',
				type : 'string'
			},
			{
				name : 'tk1Val',
				type : 'string'
			},
			{
				name : 'tk2Val',
				type : 'string'
			},
			{
				name : 'tk3Val',
				type : 'string'
			},
			{
				name : 'tk4Val',
				type : 'string'
			},
			{
				name : 'tk5Val',
				type : 'string'
			},
			{
				name : 'tk6Val',
				type : 'string'
			},
			{
				name : 'tk7Val',
				type : 'string'
			},
			{
				name : 'tk8Val',
				type : 'string'
			},
			{
				name : 'tk9Val',
				type : 'string'
			},
			{
				name : 'tk10Val',
				type : 'string'
			},
			{
				name : 'isNoBillingCutoffs',
				type : 'int'
			},
			{
				name : 'isSendChecktoClient',
				type : 'int'
			},
			{
				name : 'checkStubDetail',
				type : 'string'
			},
			{
				name : 'isEmailReportstoClient',
				type : 'int'
			},
			{
				name : 'isZipReports',
				type : 'int'
			},
			{
				name : 'isActive',
				type : 'int'
			},
			{
				name : 'isSession',
				type : 'int'
			},
			{
				name : 'isCfwtExempt',
				type : 'int'
			},
			{
				name : 'isSickTimeAccrual',
				type : 'int'
			},
			{
				name : 'deleted',
				type : 'int'
			},
			{
				name : 'updateCount',
				type : 'int'
			},
			{
				name : 'updateUser',
				type : 'int'
			},
			{
				name : 'updateDatetime',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(record.data.updateDatetime), Helper.getDefaultDateTimeFormat());
				}
			}
			]

});