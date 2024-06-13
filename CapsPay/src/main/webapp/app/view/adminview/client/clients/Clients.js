/**
 * Client - clients detail view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.client.clients.Clients', {
	extend : 'Ext.form.Panel',
	xtype : 'client-clients',
	title : 'Clients',
	requires : ['Ext.container.Container', 'Ext.grid.filters.Filters', 'CapsPay.view.adminview.client.clients.ClientsController', 'CapsPay.view.adminview.client.clients.ClientsModel', 'CapsPay.view.adminview.client.clients.ClientsForm', 'CapsPay.view.common.CustomGrid'],
	controller : 'client-clients-viewctrl',
	viewModel : {
		type : 'client-clients-viewmodel'
	},
	// added property to get the grid object and form xtype dynamically
	gridReference : 'clientsGrid',
	formReference : 'clientsForm',
	// End
	layout : {
		type : 'border',
		align : 'stretch',
		pack : 'start'
	},
	items : [{
		region : 'center',
		xtype : 'customgrid',
		enableGridFilter : true,
		// this model name property is used to add column level filter based
		// upon model data type
		modelName : 'CapsPay.model.client.Clients',
		enablePaging : {
			storeName : '{clientList}'
		},
		reference : 'clientsGrid',
		columns : [{
			xtype : 'rownumberer',
			minWidth : 40
		}, {
			text : 'ClientId',
			minWidth : 100,
			hidden : true,
			dataIndex : 'clientId'
		}, {
			text : 'Client Name',
			minWidth : 200,
			flex : 1,
			dataIndex : 'clientName',
			renderer : function(value, meta, record) {
				if (value != undefined && value != null) {
					return record.get('clientName') + ' - '+ record.get('amCustomerNum');
				} else {
					return value;
				}
			},
			filterField : true
		}, {
			text : 'AKA Name',
			minWidth : 200,
			dataIndex : 'akaName',
			filterField : true
		}, {
			text : 'Client Type',
			minWidth : 200,
			dataIndex : 'clientType',
			filterField : true
		}, {
			text : 'Client Parent',
			minWidth : 200,
			dataIndex : 'clientParent',
			filterField : true
		}, {
			text : 'TrackingKeySetId',
			minWidth : 120,
			hidden : true,
			dataIndex : 'trackingKeySetId'
		}, {
			text : 'AM Dept',
			minWidth : 150,
			dataIndex : 'amDepartment',
			filterField : true
		}, {
			text : 'User ID Prefix',
			minWidth : 150,
			dataIndex : 'userIdPrefix',
			filterField : true
		}, {
			text : 'SOW',
			minWidth : 100,
			dataIndex : 'timeCardSow'
		}, {
			text : 'Waive Mp',
			minWidth : 100,
			hidden : true,
			align : 'center',
			dataIndex : 'waiveMp'
		}, {
			text : 'IgnorePremiumOt',
			minWidth : 100,
			hidden : true,
			align : 'center',
			dataIndex : 'ignorePremiumOt'
		}, /*
			 * { text : 'Calc Fringes', minWidth : 100, align : 'center', dataIndex : 'calcFringes' },
			 */{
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
			dataIndex : 'allowClientUse'
		}, {
			text : 'Client Number',
			minWidth : 100,
			hidden : true,
			align : 'center',
			dataIndex : 'amCustomerNum',
			filterField : true
		}, {
			text : 'Client Coordinator Email',
			minWidth : 150,
			hidden : true,
			align : 'center',
			dataIndex : 'clientCoordinatorEmail'
		}, {
			text : 'ProducersWeek Sow',
			minWidth : 120,
			hidden : true,
			align : 'center',
			dataIndex : 'producersWeekSow'
		}, {
			text : 'Costcode Mapping',
			hidden : true,
			minWidth : 120,
			align : 'center',
			dataIndex : 'useCostcodeMapping'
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
			dataIndex : 'hideGrossFromProjectUser'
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
			dataIndex : 'unlockCommercialOccPayRates'
		}, {
			text : 'Eor Id',
			minWidth : 100,
			hidden : true,
			align : 'center',
			dataIndex : 'eorId'
		}, {
			text : 'ClientBillingPool',
			minWidth : 150,
			hidden : true,
			align : 'center',
			dataIndex : 'clientBillingPoolId'
		}, {
			text : 'ReportGroup',
			minWidth : 150,
			hidden : true,
			align : 'center',
			dataIndex : 'reportGroupId'
		}, {
			text : 'ProductLine',
			minWidth : 120,
			hidden : true,
			align : 'center',
			dataIndex : 'productLineId'
		}, {
			text : 'DiskFormat',
			minWidth : 150,
			hidden : true,
			dataIndex : 'diskFormatId'
		}, {
			text : 'CostGroup',
			minWidth : 100,
			hidden : true,
			align : 'center',
			dataIndex : 'costGroupId'
		}, {
			text : 'WcGroup',
			minWidth : 150,
			hidden : true,
			align : 'center',
			dataIndex : 'wcGroupId'
		}, {
			text : 'HomeVenue',
			minWidth : 150,
			hidden : true,
			align : 'center',
			dataIndex : 'homeVenue',
			filterField : true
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
		},{
			text : 'Self Insured',
			flex : 1,
			minWidth : 150,
			hidden : true,
			dataIndex : 'isSelfInsured'
		},{
			text : 'Original Setup Date',
			flex : 1,
			minWidth : 150,
			hidden : true,
			dataIndex : 'originalSetupDate'
		}, {
			text : 'Send Check To Client',
			minWidth : 150,
			dataIndex : 'isSendCheckToClient'
		}, {
			text : 'Check Sub Detail',
			minWidth : 150,
			hidden : true,
			align : 'center',
			dataIndex : 'checkStubDetail'
		}, {
			text : 'Is No Billing Cutoffs',
			minWidth : 150,
			hidden : true,
			align : 'center',
			dataIndex : 'isNoBillingCutoffs'
		}, {
			text : 'ClientParentId',
			hidden : true,
			minWidth : 120,
			align : 'center',
			dataIndex : 'clientParentId'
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
			dataIndex : 'isForceSuiOnRes'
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
			dataIndex : 'isNoBillFutaCr'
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
			dataIndex : 'creditTerms'
		}, {
			text : 'Credit Limit',
			hidden : true,
			minWidth : 100,
			renderer : Ext.util.Format.numberRenderer('0.00'),
			dataIndex : 'creditLimit'
		}, {
			text : 'Created Date',
			minWidth : 100,
			hidden : true,
			align : 'center',
			dataIndex : 'createDate'
		}, {
			text : 'Start Work Period',
			minWidth : 150,
			hidden : true,
			align : 'center',
			dataIndex : 'startOfWorkPeriod'
		}, {
			text : 'InvoiceGroupCount',
			minWidth : 120,
			hidden : true,
			dataIndex : 'invoiceCount'
		}, {
			text : 'WageBasePerClient',
			minWidth : 120,
			align : 'center',
			hidden : true,
			dataIndex : 'wageBasePerClient'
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
			text : 'OT Across Projects',
			hidden : true,
			dataIndex : 'isOtAcrossProjects'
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
		},{
			text : 'Pay Period Start Date',
			hidden : true,
			dataIndex : 'payPeriodStartDate'
		},{
			text : 'Pay Period SOW',
			hidden : true,
			dataIndex : 'payPeriodSOW'
		},{
			text : 'Has Pay Period',
			hidden : true,
			dataIndex : 'hasPayPeriod'
		},{
			text : 'AICP Member',
			hidden : true,
			dataIndex : 'isAICPMember'			
		}, { 
	        text : 'Volume Based Rebate',
		    hidden : true,
		    dataIndex : 'isVolumeBasedRebate'
		},{ 
	        text : 'AICP 401K',
		    hidden : true,
		    dataIndex : 'isAicp401k'
		}, {
			text : 'Auto Invoice Report Group',
			minWidth : 150,
			hidden : true,
			align : 'center',
			dataIndex : 'autoInvoiceReportGroupId'
		},{
			text : 'Use nondiscretionary paycodes for MP and OT rules',
			hidden : true,
			dataIndex : 'isUseNondiscretionaryPaycodes'
		},{
			text : 'Allow Project Creation On Ext Portal',
			hidden : true,
			dataIndex : 'isAllowProjectCreationOnExtPortal'
		},{
			text : 'Allow Sage Export',
			hidden : true,
			dataIndex : 'isSageExport'
		}],
		bind : {
			store : '{clientList}'
		},
		flex : 1,
		listeners : {
			itemdblclick : 'onClientGridSelected'
		}
	}, {
		xtype : 'client-clientsform',
		region : 'south',
		url : 'clientsController/saveOrUpdateClients',
		flex : 3,
		maxHeight : 500,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		permissionType : 'ClClient',
		reference : 'clientsForm'
	}]
});