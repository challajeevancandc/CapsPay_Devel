/**
 * client - Projects model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.client.Projects', {
	extend : 'Ext.data.Model',
	fields : [
			{
				name : 'id' // idproject
			},
			{
				name : 'idclient'
			},
			{
				name : 'idtrackingKeySet'
			},
			{
				name : 'idReportGroup'
			},
			{
				name : 'idclientProdJobNum'
			},
			{
				name : 'idClientBillingContact'
			},
			{
				name : 'idWcGroup'
			},
			{
				name : 'idcostGroup'
			},
			{
				name : 'projName'
			},
			{
				name : 'jobNumber'
			},
			{
				name : 'signatoryNumber'
			},
			{
				name : 'contactName'
			},
			{
				name : 'description'
			},
			{
				name : 'contactPhone'
			},
			{
				name : 'contactEmail'
			},
			{
				name : 'contractType'
			},
			{
				name : 'budget'
			},
			{
				name : 'projectCategory'
			},
			{
				name : 'projectSpecialRule'
			},
			{
				name : 'startOfProducersWeek'
			},
			{
				name : 'principalPhotoStartDate'
			},
			{
				name : 'useFrenchHours'
			},
			{
				name : 'allowWalkingMeals'
			},
			{
				name : 'optionToWaiveMp'
			},
			{
				name : 'waiveMp'
			},
			{
				name : 'ignorePremiumOt'
			},
			{
				name : 'travelAtOtPremRate'
			},
			{
				name : 'forceZeroScale'
			},
			{
				name : 'amJobNum'
			},
			{
				name : 'idunionJurisdiction'
			},
			{
				name : 'wcompTypeCode'
			},
			{
				name : 'allowPayBelowScale'
			},
			{
				name : 'useCostcodeMapping'
			},
			{
				name : 'amDept'
			},
			{
				name : 'workZone'
			},
			{
				name : 'defaultOnProd'
			},
			{
				name : 'defaultTimeIn'
			},
			{
				name : 'defaultTimeM1Out'
			},
			{
				name : 'defaultTimeM1In'
			},
			{
				name : 'defaultTimeOut'
			},
			{
				name : 'tk1Val'
			},
			{
				name : 'tk2Val'
			},
			{
				name : 'tk3Val'
			},
			{
				name : 'tk4Val'
			},
			{
				name : 'tk5Val'
			},
			{
				name : 'tk6Val'
			},
			{
				name : 'tk7Val'
			},
			{
				name : 'tk8Val'
			},
			{
				name : 'tk9Val'
			},
			{
				name : 'tk10Val'
			},
			{
				name : 'isNoBillingCutoffs'
			},
			{
				name : 'isSendChecktoClient'
			},
			{
				name : 'checkStubDetail'
			},
			{
				name : 'isEmailReportstoClient'
			},
			{
				name : 'isZipReports'
			},
			{
				name : 'isActive'
			},
			{
				name : 'isSession'
			},
			{
				name : 'isCfwtExempt'
			},
			{
				name : 'isSickTimeAccrual'
			},
			{
				name : 'deleted'
			},
			{
				name : 'updateCount'
			},
			{
				name : 'updateUser'
			},
			{
				name : 'updateDatetime',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(
							record.data.updateDatetime), Helper
							.getDefaultDateTimeFormat());
				}
			}
			]

});