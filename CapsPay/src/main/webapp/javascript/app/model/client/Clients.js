/**
 * Clients model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.client.Clients', {
	extend : 'Ext.data.Model',
	fields : [
			{
				name : 'id',
				type : 'int'
			},
			{
				name : 'clientName',
				type : 'string'
			},
			{
				name : 'clientDescription',
				type : 'string'
			},
			{
				name : 'clientType',
				type : 'string'
			},
			{
				name : 'idTrackingKeySet',
				type : 'int'
			},
			{
				name : 'amDept',
				type : 'string'
			},
			{
				name : 'userIdPrefix',
				type : 'string'
			},
			{
				name : 'timecardSOW',
				type : 'string'
			},
			{
				name : 'isActive',
				type : 'int'
			},
			{
				name : 'projectCount',
				type : 'int'
			},
			{
				name : 'isSendCheckToClient',
				type : 'int'
			},
			{
				name : 'isWaiveMp',
				type : 'int'
			},
			{
				name : 'ignorePremiumOt',
				type : 'int'
			},
			{
				name : 'calcFringes',
				type : 'int'
			},
			{
				name : 'calcTaxes',
				type : 'int'
			},
			{
				name : 'isAllowClientUse',
				type : 'int'
			},
			{
				name : 'clientNumber',
				type : 'int'
			},
			{
				name : 'clientCoordinatorEmail',
				type : 'string'
			},
			{
				name : 'capsCoordinatorEmail',
				type : 'string'
			},
			{
				name : 'producersWeekSOW',
				type : 'string'
			},
			{
				name : 'inclGoldHrsinWeekGty',
				type : 'int'
			},
			{
				name : 'isUseCostCodeMapping',
				type : 'int'
			},
			{
				name : 'isHideGrossFromProjectUser',
				type : 'int'
			},
			{
				name : 'isEgnyte',
				type : 'int'
			},
			{
				name : 'startOfProducersWeek',
				type : 'date'
			},
			{
				name : 'isUnlockCommercialOccPayRates',
				type : 'int'
			},
			{
				name : 'idEor',
				type : 'int'
			},
			{
				name : 'clientBillingPool',
				type : 'int'
			},
			{
				name : 'reportGroup',
				type : 'int'
			},
			{
				name : 'productLine',
				type : 'int'
			},
			{
				name : 'diskFormat',
				type : 'int'
			},
			{
				name : 'costGroup',
				type : 'int'
			},
			{
				name : 'wcGroup',
				type : 'int'
			},
			{
				name : 'homeVenue',
				type : 'string'
			},
			{
				name : 'isAutoTimecardRefresh',
				type : 'int'
			},
			{
				name : 'isUseShow',
				type : 'int'
			},
			{
				name : 'checkSubDetail',
				type : 'string'
			},
			{
				name : 'isNoBillingCutoffs',
				type : 'int'
			},
			{
				name : 'idClientParent',
				type : 'int'
			},
			{
				name : 'isAllowEmployeePunch',
				type : 'int'
			},
			{
				name : 'isForceSUIOnRes',
				type : 'int'
			},
			{
				name : 'isForceWcOnRes',
				type : 'int'
			},
			{
				name : 'isForceNoFringeCalc',
				type : 'int'
			},
			{
				name : 'isDontBillFutaCR',
				type : 'int'
			},
			{
				name : 'externalClientIdLen',
				type : 'int'
			},
			{
				name : 'externalClientId',
				type : 'string'
			},
			{
				name : 'creditTerm',
				type : 'string'
			},
			{
				name : 'creditLimit',
				type : 'float'
			},
			{
				name : 'createdDate',
				type : 'date'
			},
			{
				name : 'startOfWorkPeriod',
				type : 'date'
			},
			{
				name : 'capsCoordinator2',
				type : 'int'
			},
			{
				name : 'invoiceGroupCount',
				type : 'int'
			},
			{
				name : 'isWageBasePerClient',
				type : 'int'
			},
			{
				name : 'fienNumber',
				type : 'string'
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
				name : 'updateDatetime',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(
							record.data.updateDatetime), Helper
							.getDefaultDateTimeFormat());
				}
			}, {
				name : 'updateCount',
				type : 'int'
			}, {
				name : 'updateUser',
				type : 'int'
			}

	]

});