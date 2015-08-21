/**
 * Clients model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.client.Clients', {
	extend : 'Ext.data.Model',
	fields : [ {
		name : 'id'
	}, {
		name : 'clientName'  
	}, {
		name : 'clientDescription'  
	}, {
		name : 'clientType'
	}, {
		name : 'idTrackingKeySet'
	}, {
		name : 'amDept'
	}, {
		name : 'userIdPrefix'
	}, {
		name : 'timecardSOW'
	}, {
		name : 'isActive'
	}, {
		name : 'projectCount'
	}, {
		name : 'isSendCheckToClient'
	}, {
		name : 'isWaiveMp'
	}, {
		name : 'ignorePremiumOt'
	}, {
		name : 'calcFringes'
	}, {
		name : 'calcTaxes'
	}, {
		name : 'isAllowClientUse'
	}, {
		name : 'clientNumber'
	}, {
		name : 'clientCoordinatorEmail'
	}, {
		name : 'capsCoordinatorEmail'
	}, {
		name : 'producersWeekSOW'
	}, {
		name : 'inclGoldHrsinWeekGty'
	}, {
		name : 'isUseCostCodeMapping'
	}, {
		name : 'isHideGrossFromProjectUser'
	}, {
		name : 'isEgnyte'
	}, {
		name : 'startOfProducersWeek'
	}, {
		name : 'isUnlockCommercialOccPayRates'
	}, {
		name : 'idEor'
	}, {
		name : 'clientBillingPool'
	}, {
		name : 'reportGroup'
	}, {
		name : 'productLine'
	}, {
		name : 'diskFormat'
	}, {
		name : 'costGroup'
	}, {
		name : 'wcGroup'
	}, {
		name : 'homeVenue'
	}, {
		name : 'isAutoTimecardRefresh'
	}, {
		name : 'isUseShow'
	}, {
		name : 'checkSubDetail'
	}, {
		name : 'isNoBillingCutoffs'
	}, {
		name : 'idClientParent'
	}, {
		name : 'isAllowEmployeePunch'
	}, {
		name : 'isForceSUIOnRes'
	}, {
		name : 'isForceWcOnRes'
	}, {
		name : 'isForceNoFringeCalc'
	}, {
		name : 'isDontBillFutaCR'
	}, {
		name : 'externalClientIdLen'
	}, {
		name : 'externalClientId'
	}, {
		name : 'creditTerm'
	}, {
		name : 'creditLimit'
	}, {
		name : 'createdDate'
	}, {
		name : 'startOfWorkPeriod'
	}, {
		name : 'capsCoordinator2'
	}, {
		name : 'invoiceGroupCount'
	}, {
		name : 'isWageBasePerClient'
	}, {
		name : 'fienNumber'
	}, {
		name : 'isSickTimeAccrual'
	}, {
		name : 'updateCount'
	}, {
		name : 'updateUser'
	}, {
		name : 'updateDatetime',
		type : 'date'
	}

	]

});