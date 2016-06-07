/**
 * Client - clients detail view
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.client.clients.Clients', {
	extend : 'Ext.container.Container',
	xtype : 'client-clients',
	title : 'Clients',
	requires : [ 'Ext.container.Container', 'Ext.grid.filters.Filters',
			'CapsPay.view.adminview.client.clients.ClientsController',
			'CapsPay.view.adminview.client.clients.ClientsModel',
			'CapsPay.view.adminview.client.clients.ClientsForm',
			'CapsPay.view.common.CustomGrid' ],
	controller : 'client-clients-viewctrl',
	viewModel : {
		type : 'client-clients-viewmodel'
	},
	//added property to get the grid object and form xtype dynamically
	gridReference : 'clientsGrid',
	formReference : 'clientsForm',
	//End
	layout : {
		type : 'border',
		align : 'stretch',
		pack : 'start'
	},
	items : [ {
		region : 'center',
		xtype : 'customgrid',
		enableGridFilter : true,
		// this model name property is used to add column level filter based
		// upon model data type
		modelName : 'CapsPay.model.client.Clients',
	    enablePaging:{storeName : '{clientList}'},
		reference : 'clientsGrid',
		columns : [ {
			xtype : 'rownumberer',
			minWidth : 40
		}, {
			text : 'ClientId',
			minWidth:100,
			hidden:true,
			dataIndex : 'clientId'
		}, {
			text : 'Client Name',
			minWidth:200,
			flex : 1,
			dataIndex : 'clientName',
			filterField:true
		}, {
			text : 'Client Type',
			minWidth:200,
			dataIndex : 'clientType',
			filterField:true
		}, {
			text : 'TrackingKeySetId',
			minWidth : 120,
			hidden : true,
			dataIndex : 'trackingKeySetId',
			filterField:true
		}, {
			text : 'AM Dept',
			minWidth:150,
			dataIndex : 'amDepartment',
			filterField:true
		}, {
			text : 'User ID Prefix',
			minWidth:150,
			dataIndex : 'userIdPrefix',
			filterField:true
		}, {
			text : 'SOW',
			minWidth:100,
			dataIndex : 'timeCardSow',
			filterField:true
		}, {
			text : 'Waive Mp',
			minWidth : 100,
			hidden : true,
			align : 'center',
			dataIndex : 'waiveMp',
			filterField:{
				xtype:'combobox',
				store : [
					['=0', '0'],
					['=1', '1']
				]
			}
		}, {
			text : 'IgnorePremiumOt',
			minWidth : 100,
			hidden : true,
			align : 'center',
			dataIndex : 'ignorePremiumOt',
			filterField:true
		}, /*{
			text : 'Calc Fringes',
			minWidth : 100,
			align : 'center',
			dataIndex : 'calcFringes'
		},*/ {
			text : 'Calc Taxes',
			minWidth : 100,
			hidden : true,
			align : 'center',
			dataIndex : 'calcTaxes',
			filterField:true
		}, {
			text : 'Allow Client Use',
			minWidth : 100,
			hidden : true,
			align : 'center',
			dataIndex : 'allowClientUse',
			filterField:{
				xtype:'combobox',
				store : [
					['=0', '0'],
					['=1', '1']
				]
			}
		}, {
			text : 'Client Number',
			minWidth : 100,
			hidden : true,
			align : 'center',
			dataIndex : 'amCustomerNum',
			filterField:true
		}, {
			text : 'Client Coordinator Email',
			minWidth : 150,
			hidden : true,
			align : 'center',
			dataIndex : 'clientCoordinatorEmail',
			filterField:true
		}, {
			text : 'ProducersWeek Sow',
			minWidth : 120,
			hidden : true,
			align : 'center',
			dataIndex : 'producersWeekSow',
			filterField:true
		},
		{
			text : 'Costcode Mapping',
			hidden : true,
			minWidth : 120,
			align : 'center',
			dataIndex : 'useCostcodeMapping',
			filterField:true
		}, {
			text : 'Active',
			minWidth : 100,
			hidden : true,
			align : 'center',
			dataIndex : 'isActive',
			filterField:{
				xtype:'combobox',
				store : [
					['=0', '0'],
					['=1', '1']
				]
			}
		}, {
			text : 'Hide Gross From Project User',
			minWidth : 150,
			hidden : true,
			align : 'center',
			dataIndex : 'hideGrossFromProjectUser',
			filterField:{
				xtype:'combobox',
				store : [
					['=0', '0'],
					['=1', '1']
				]
			}
		}, {
			text : 'Start Of Producers Week',
			minWidth : 120,
			hidden : true,
			align : 'center',
			dataIndex : 'startOfProducersWeek',
			filterField:true
		}, {
			text : 'Unlock Commercial Occ PayRates',
			flex : 1,
			minWidth : 150,
			hidden : true,
			dataIndex : 'unlockCommercialOccPayRates',
			filterField:{
				xtype:'combobox',
				store : [
					['=0', '0'],
					['=1', '1']
				]
			}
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
			filterField:true
		}, {
			text : 'Project Count',
			minWidth : 120,
			align : 'center',
			dataIndex : 'projectCount',
			filterField:true
		}, {
			text : 'Auto Timecard Refresh',
			flex : 1,
			minWidth : 150,
			hidden : true,
			dataIndex : 'isAutoTimecardRefresh',
			filterField:{
				xtype:'combobox',
				store : [
					['=0', '0'],
					['=1', '1']
				]
			}
		}, {
			text : 'Send Check To Client',
			minWidth : 150,
			dataIndex : 'isSendCheckToClient',
			filterField:{
				xtype:'combobox',
				store : [
					['=0', '0'],
					['=1', '1']
				]
			}
		}, {
			text : 'Check Sub Detail',
			minWidth : 150,
			hidden : true,
			align : 'center',
			dataIndex : 'checkStubDetail',
			filterField:true
		}, {
			text : 'Is No Billing Cutoffs',
			minWidth : 150,
			hidden : true,
			align : 'center',
			dataIndex : 'isNoBillingCutoffs',
			filterField:{
				xtype:'combobox',
				store : [
					['=0', '0'],
					['=1', '1']
				]
			}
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
			dataIndex : 'isForceSuiOnRes',
			filterField:{
				xtype:'combobox',
				store : [
					['=0', '0'],
					['=1', '1']
				]
			}
		}, {
			text : 'Force WC Res',
			hidden : true,
			minWidth : 150,
			dataIndex : 'isForceWcOnRes',
			filterField:{
				xtype:'combobox',
				store : [
					['=0', '0'],
					['=1', '1']
				]
			}
		}, {
			text : 'Force No Fringe Calc',
			minWidth : 150,
			hidden : true,
			align : 'center',
			dataIndex : 'isForceNoFringeCalc',
			filterField:{
				xtype:'combobox',
				store : [
					['=0', '0'],
					['=1', '1']
				]
			}
		}, {
			text : 'No Bill FUTA CR',
			minWidth : 150,
			hidden : true,
			align : 'center',
			dataIndex : 'isNoBillFutaCr',
			filterField:{
				xtype:'combobox',
				store : [
					['=0', '0'],
					['=1', '1']
				]
			}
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
			dataIndex : 'creditTerms',
			filterField:true
		}, {
			text : 'Credit Limit',
			hidden : true,
			minWidth : 100,
			renderer : Ext.util.Format.numberRenderer('0.00'),
			dataIndex : 'creditLimit',
			filterField:true
		}, {
			text : 'Created Date',
			minWidth : 100,
			hidden : true,
			align : 'center',
			dataIndex : 'createDate',
			filterField:true
		}, {
			text : 'Start Work Period',
			minWidth : 150,
			hidden : true,
			align : 'center',
			dataIndex : 'startOfWorkPeriod',
			filterField:true
		}, {
			text : 'InvoiceGroupCount',
			minWidth : 120,
			hidden : true,
			dataIndex : 'invoiceCount',
			filterField:true
		}, {
			text : 'WageBasePerClient',
			minWidth : 120,
			align : 'center',
			hidden : true,
			dataIndex : 'wageBasePerClient',
			filterField:true
		}, {
			text : 'FEIN Number',
			minWidth : 120,
			hidden : true,
			dataIndex : 'feinNumber',
			filterField:true
		}, {
			text : 'Sick Time Accrual',
			hidden : true,
			dataIndex : 'isSickTimeAccrual',
			filterField:{
				xtype:'combobox',
				store : [
					['=0', '0'],
					['=1', '1']
				]
			}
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
	}

	]
});