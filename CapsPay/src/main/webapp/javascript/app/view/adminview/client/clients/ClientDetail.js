/**
 * Client - clients detail view
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.client.clients.ClientDetail', {
	extend : 'Ext.container.Container',
	xtype : 'client-clientdetail',
	title : 'Clients',
	requires : [ 'Ext.container.Container',
			'CapsPay.view.adminview.client.clients.ClientDetailController',
			'CapsPay.view.adminview.client.clients.ClientDetailModel',
			'CapsPay.view.adminview.client.clients.ClientForm',
			'CapsPay.view.common.CustomGrid' ],
	controller : 'client-clientdetail-viewctrl',
	viewModel : {
		type : 'client-clientdetail-viewmodel'
	},
	//added property to get the grid object and form xtype dynamically
	gridReference : 'clientGrid',
	formReference : 'clientForm',
	//End
	layout : {
		type : 'border',
		align : 'stretch',
		pack : 'start'
	},
	items : [ {
		region : 'center',
		xtype : 'customgrid',
		// this model name property is used to add column level filter based
		// upon model data type
		modelName : 'CapsPay.model.client.Clients',
	    enablePaging:{storeName : '{clientList}'},
		reference : 'clientGrid',
		columns : [ {
			xtype : 'rownumberer'
		}, {
			text : 'IdClient',
			minWidth:100,
			hidden:true,
			dataIndex : 'idClient'
		}, {
			text : 'Client Name',
			minWidth:200,
			flex : 1,
			dataIndex : 'clientName'
		}, {
			text : 'Client Type',
			minWidth:200,
			dataIndex : 'clientType'
		}, {
			text : 'IdTrackingKeySet',
			minWidth : 120,
			hidden : true,
			dataIndex : 'idTrackingKeySet'
		}, {
			text : 'AM Dept',
			minWidth:150,
			dataIndex : 'amDept'
		}, {
			text : 'User ID Prefix',
			minWidth:150,
			dataIndex : 'userIdPrefix'
		}, {
			text : 'SOW',
			minWidth:100,
			dataIndex : 'timecardSOW'
		}, {
			text : 'Waive Mp',
			minWidth : 100,
			hidden : true,
			align : 'center',
			dataIndex : 'isWaiveMp'
		}, {
			text : 'IgnorePremiumOt',
			minWidth : 100,
			hidden : true,
			align : 'center',
			dataIndex : 'ignorePremiumOt'
		}, {
			text : 'Calc Fringes',
			minWidth : 100,
			align : 'center',
			dataIndex : 'calcFringes'
		}, {
			text : 'Calc Taxes',
			minWidth : 100,
			hidden : true,
			align : 'center',
			dataIndex : 'calcTaxes'
		}, {
			text : 'Allow Client Use',
			minWidth : 100,
			hidden : true,
			align : 'center',
			dataIndex : 'isAllowClientUse'
		}, {
			text : 'Client Number',
			minWidth : 100,
			hidden : true,
			align : 'center',
			dataIndex : 'clientNumber'
		}, {
			text : 'Client Coordinator Email',
			minWidth : 150,
			hidden : true,
			align : 'center',
			dataIndex : 'clientCoordinatorEmail'
		}, {
			text : 'Caps Coordinator Email',
			minWidth : 150,
			hidden : true,
			align : 'center',
			dataIndex : 'capsCoordinatorEmail'
		}, {
			text : 'ProducersWeek Sow',
			minWidth : 120,
			hidden : true,
			align : 'center',
			dataIndex : 'producersWeekSOW'
		}, {
			text : 'Incl Gold Hrs In Weekly Gty',
			flex : 1,
			minWidth : 150,
			hidden : true,
			dataIndex : 'inclGoldHrsinWeekGty'
		}, {
			text : 'Costcode Mapping',
			hidden : true,
			minWidth : 120,
			align : 'center',
			dataIndex : 'isUseCostCodeMapping'
		}, {
			text : 'Active',
			minWidth : 100,
			hidden : true,
			align : 'center',
			dataIndex : 'isActive'
		}, {
			text : 'Hide Gross From Project User',
			minWidth : 150,
			hidden : true,
			align : 'center',
			dataIndex : 'isHideGrossFromProjectUser'
		}, {
			text : 'Start Of Producers Week',
			minWidth : 120,
			hidden : true,
			align : 'center',
			dataIndex : 'startOfProducersWeek'
		}, {
			text : 'Unlock Commercial Occ PayRates',
			flex : 1,
			minWidth : 150,
			hidden : true,
			dataIndex : 'isUnlockCommercialOccPayRates'
		}, {
			text : 'Id Eor',
			minWidth : 100,
			hidden : true,
			align : 'center',
			dataIndex : 'idEor'
		}, {
			text : 'ClientBillingPool',
			minWidth : 150,
			hidden : true,
			align : 'center',
			dataIndex : 'ClientBillingPool'
		}, {
			text : 'ReportGroup',
			minWidth : 150,
			hidden : true,
			align : 'center',
			dataIndex : 'reportGroup'
		}, {
			text : 'ProductLine',
			minWidth : 120,
			hidden : true,
			align : 'center',
			dataIndex : 'productLine'
		}, {
			text : 'DiskFormat',
			minWidth : 150,
			hidden : true,
			dataIndex : 'diskFormat'
		}, {
			text : 'CostGroup',
			minWidth : 100,
			hidden : true,
			align : 'center',
			dataIndex : 'costGroup'
		}, {
			text : 'WcGroup',
			minWidth : 150,
			hidden : true,
			align : 'center',
			dataIndex : 'wcGroup'
		}, {
			text : 'HomeVenue',
			minWidth : 150,
			hidden : true,
			align : 'center',
			dataIndex : 'homeVenue'
		}, {
			text : 'Project Count',
			minWidth : 120,
			align : 'center',
			dataIndex : 'projectCount'
		}, {
			text : 'Auto Timecard Refresh',
			flex : 1,
			minWidth : 150,
			hidden : true,
			dataIndex : 'isAutoTimecardRefresh'
		}, {
			text : 'Use Show Maint',
			hidden : true,
			minWidth : 100,
			align : 'center',
			dataIndex : 'isUseShow'
		}, {
			text : 'Send Check To Client',
			minWidth : 150,
			dataIndex : 'isSendCheckToClient'
		}, {
			text : 'Check Sub Detail',
			minWidth : 150,
			hidden : true,
			align : 'center',
			dataIndex : 'checkSubDetail'
		}, {
			text : 'Is No Billing Cutoffs',
			minWidth : 150,
			hidden : true,
			align : 'center',
			dataIndex : 'isNoBillingCutoffs'
		}, {
			text : 'IdClientParent',
			hidden : true,
			minWidth : 120,
			align : 'center',
			dataIndex : 'idClientParent'
		}, {
			text : 'Employee Punches',
			minWidth : 120,
			hidden : true,
			dataIndex : 'isAllowEmployeePunch'
		}, {
			text : 'Force SUI Res',
			hidden : true,
			minWidth : 100,
			align : 'center',
			dataIndex : 'isForceSUIOnRes'
		}, {
			text : 'Force WC Res',
			hidden : true,
			minWidth : 150,
			dataIndex : 'isForceWcOnRes'
		}, {
			text : 'Force No Fringe Calc',
			minWidth : 150,
			hidden : true,
			align : 'center',
			dataIndex : 'isForceNoFringeCalc'
		}, {
			text : 'No Bill FUTA CR',
			minWidth : 150,
			hidden : true,
			align : 'center',
			dataIndex : 'isDontBillFutaCR'
		}, {
			text : 'External Client Id',
			minWidth : 120,
			hidden : true,
			align : 'center',
			dataIndex : 'externalClientId'
		}, {
			text : 'External Client Id Len',
			minWidth : 140,
			hidden : true,
			dataIndex : 'externalClientIdLen'
		}, {
			text : 'Credit Terms',
			minWidth : 100,
			hidden : true,
			align : 'center',
			dataIndex : 'creditTerm'
		}, {
			text : 'Credit Limit',
			hidden : true,
			minWidth : 100,
			dataIndex : 'creditLimit'
		}, {
			text : 'Created Date',
			minWidth : 100,
			hidden : true,
			align : 'center',
			dataIndex : 'createdDate'
		}, {
			text : 'Start Work Period',
			minWidth : 150,
			hidden : true,
			align : 'center',
			dataIndex : 'startOfWorkPeriod'
		}, {
			text : 'Caps Cordinator Email 2',
			minWidth : 150,
			align : 'center',
			hidden : true,
			dataIndex : 'capsCoordinator2'
		}, {
			text : 'InvoiceGroupCount',
			minWidth : 120,
			hidden : true,
			dataIndex : 'invoiceGroupCount'
		}, {
			text : 'WageBasePerClient',
			minWidth : 120,
			align : 'center',
			hidden : true,
			dataIndex : 'isWageBasePerClient'
		}, {
			text : 'FEIN Number',
			minWidth : 120,
			hidden : true,
			dataIndex : 'feinNumber'
		}, {
			text : 'Sick Time Accrual',
			hidden : true,
			dataIndex : 'isSickTimeAccrual'
		}, {
			text : 'Update Count',
			minWidth : 120,
			align : 'center',
			hidden : true,
			dataIndex : 'updateCount'
		}, {
			text : 'UpdateUser',
			minWidth : 120,
			hidden : true,
			dataIndex : 'updateUser'
		}, {
			text : 'UpdateDatetime',
			hidden : true,
			dataIndex : 'updateDatetime'
		} ],
		bind : {
			store : '{clientList}'
		},
		flex : 1
	}, {
		xtype : 'client-clientform',
		region : 'south',
		url : '',
		flex : 3,
		maxHeight : 500,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		reference : 'clientForm'
	}

	]
});