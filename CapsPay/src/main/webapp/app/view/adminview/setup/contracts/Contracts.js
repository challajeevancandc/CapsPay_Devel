/**
 * Setup-contracts detail view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.contracts.Contracts', {
	extend : 'Ext.container.Container',
	xtype : 'setup-contracts',
	title : 'Contracts',
	requires : ['Ext.container.Container', 'Ext.grid.filters.Filters', 'CapsPay.view.adminview.setup.contracts.ContractsController', 'CapsPay.view.adminview.setup.contracts.ContractsModel', 'CapsPay.view.adminview.setup.contracts.ContractsForm', 'CapsPay.view.common.CustomGrid'],
	controller : 'setup-contracts-viewctrl',
	viewModel : {
		type : 'setup-contracts-viewmodel'
	},
	// added property to get the grid object and form dynamically
	gridReference : 'setupContractsGrid',
	formReference : 'setupContractsForm',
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
		// this model name property is used to add column level filter based upon model data type
		modelName : 'CapsPay.model.setup.Contracts',
		reference : 'setupContractsGrid',
		columns : [{
			xtype : 'rownumberer',
			resizable : true,
			minWidth : 40
		}, {
			text : 'Contract Name',
			minWidth : 250,
			dataIndex : 'contractName',
			filterField : true
		}, {
			text : 'Description',
			flex : 1,
			minWidth : 300,
			dataIndex : 'description',
			filterField : true
		}, {
			text : 'Contract Type',
			flex : 1,
			minWidth : 180,
			dataIndex : 'contractType',
			filterField : true
		}, {
			text : 'Day Round',
			minWidth : 110,
			flex : 1,
			dataIndex : 'timeRoundingDayMins',
			filterField : true
		}, {
			text : 'Punch Round',
			minWidth : 110,
			flex : 1,
			dataIndex : 'timeRoundingPunchMins',
			filterField : true
		}, {
			text : 'ContractId',
			minWidth : 110,
			flex : 1,
			hidden : true,
			dataIndex : 'contractId'
		}, {
			text : 'AM Contract Type',
			minWidth : 130,
			flex : 1,
			hidden : true,
			dataIndex : 'amContractType'
		}, {
			text : 'Update Count',
			minWidth : 130,
			flex : 1,
			hidden : true,
			dataIndex : 'updateCount'
		}, {
			text : 'Gold Time Supported',
			minWidth : 160,
			flex : 1,
			hidden : true,
			dataIndex : 'goldTimeSupported'
		}, {
			text : 'Travel Hours Min',
			minWidth : 140,
			flex : 1,
			hidden : true,
			dataIndex : 'travelHoursMin',
			renderer : Ext.util.Format.numberRenderer('0.00')
		}, {
			text : 'Travel Hours Max',
			minWidth : 140,
			flex : 1,
			hidden : true,
			dataIndex : 'travelHoursMax',
			renderer : Ext.util.Format.numberRenderer('0.00')
		}, {
			text : 'OT Rounding Mins',
			minWidth : 140,
			flex : 1,
			hidden : true,
			dataIndex : 'otRoundingMins'
		}, {
			text : 'Consec Days from Prev Week',
			minWidth : 200,
			flex : 1,
			hidden : true,
			dataIndex : 'isPrevWeekConsecDays'
		}, {
			text : 'Sunday is Day 7',
			minWidth : 130,
			flex : 1,
			hidden : true,
			dataIndex : 'sundayIsDay7'
		}, {
			text : 'Calc Fringes',
			minWidth : 110,
			flex : 1,
			hidden : true,
			dataIndex : 'isCalcFringes'
		}, {
			text : 'Does Not Require Hire Locations',
			minWidth : 220,
			flex : 1,
			hidden : true,
			dataIndex : 'isdoesNotRequireHireLocations'
		}, {
			text : 'Same Bump On Premium Days',
			minWidth : 220,
			flex : 1,
			hidden : true,
			dataIndex : 'isSameBumpOnPremiumDays'
		}, {
			text : 'NDB Allowed',
			minWidth : 100,
			flex : 1,
			hidden : true,
			dataIndex : 'isNdbAllowed'
		}, {
			text : 'Force Prem Ot Based 10',
			minWidth : 200,
			flex : 1,
			hidden : true,
			dataIndex : 'isForcePremOtBased10'
		}, {
			text : 'Hide Drive Time',
			minWidth : 150,
			flex : 1,
			hidden : true,
			dataIndex : 'isHideDriveTime'
		}, {
			text : 'Half Day Allowed',
			minWidth : 150,
			flex : 1,
			hidden : true,
			dataIndex : 'isHalfDayAllowed'
		}, {
			text : 'Is Non Union',
			minWidth : 100,
			flex : 1,
			hidden : true,
			dataIndex : 'isNonUnion'
		}, {
			text : 'is Sick Time Accrual',
			minWidth : 100,
			flex : 1,
			hidden : true,
			dataIndex : 'isSickTimeAccrual'
		}, {
			text : 'Is Active',
			minWidth : 100,
			flex : 1,
			hidden : true,
			dataIndex : 'isActive'
		}, {
			text : 'Is Apply Producers Week',
			minWidth : 100,
			flex : 1,
			hidden : true,
			dataIndex : 'isApplyProducersWeek'
		},{
			text : 'DGA Agreement Code',
			minWidth : 100,
			flex : 1,
			hidden : true,
			dataIndex : 'dgaAgreemntCode'
		},{
			text : 'Home Plan',
			minWidth : 100,
			flex : 1,
			hidden : true,
			dataIndex : 'isHomePlan'
		},{
			text : 'SOH Applies',
			minWidth : 100,
			hidden : true,
			dataIndex : 'isSOHApplies'
		},{
			text : 'Hide Sick Leave on Check Stub',
			minWidth : 100,
			hidden : true,
			flex : 1,
			dataIndex : 'isDoNotShowSickTime'
		}],
		bind : {
			store : '{setUpContractsList}'
		},
		flex : 1
	}, {
		xtype : 'setup-contractsform',
		region : 'south',
		url : 'contractController/saveOrUpdateContract',
		flex : 2,
		maxHeight : 480,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		isCopyBtn : true,
		permissionType : 'HgContract',
		reference : 'setupContractsForm'
	}]
});