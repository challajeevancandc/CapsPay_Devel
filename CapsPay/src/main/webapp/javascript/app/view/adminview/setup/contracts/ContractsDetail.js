/**
 * Setup-contracts detail view
 * 
 * @author kshahu
 *//*

Ext.define('CapsPay.view.adminview.setup.contracts.ContractsDetail', {
	extend : 'Ext.container.Container',
	xtype : 'setup-contractsdetail',
	title : 'Contracts',
	requires : [ 'Ext.container.Container', 'Ext.grid.filters.Filters',
			'CapsPay.view.adminview.setup.contracts.ContractsDetailController',
			'CapsPay.view.adminview.setup.contracts.ContractsDetailModel',
			'CapsPay.view.adminview.setup.contracts.ContractsForm',
			'CapsPay.view.common.CustomGrid' ],
	controller : 'setup-contractsdetail-viewctrl',
	viewModel : {
		type : 'setup-contractsdetail-viewmodel'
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
	items : [ {
		region : 'center',
		xtype : 'customgrid',
		// this model name property is used to add column level filter based
		// upon model data type
		modelName : 'CapsPay.model.setup.Contracts',
		// enablePaging:{storeName : '{setUpContractsList}'},
		titleText : 'Contracts',
		reference : 'setupContractsGrid',
		columns : [ {
			xtype : 'rownumberer',
			width : 40
		}, {
			text : 'Contract Name',
			minWidth : 250,
			// resizable : false,
			dataIndex : 'contractName'
		}, {
			text : 'Description',
			flex : 1,
			minWidth : 300,
			dataIndex : 'description'
		}, {
			text : 'Contract Type',
			// resizable : false,
			flex : 1,
			minWidth : 180,
			dataIndex : 'contractType',
			filter : 'list'
		}, {
			text : 'Day Round',
			minWidth : 110,
			flex : 1,
			// resizable : false,
			dataIndex : 'timeRoundingDayMins'
		}, {
			text : 'Punch Round',
			minWidth : 110,
			flex : 1,
			// resizable : false,
			dataIndex : 'timeRoundingPunchMins'
		}, {
			text : 'IdContract',
			minWidth : 110,
			flex : 1,
			hidden : true,
			dataIndex : 'id'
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
			dataIndex : 'travelHoursMin'
		}, {
			text : 'Travel Hours Max',
			minWidth : 140,
			flex : 1,
			hidden : true,
			dataIndex : 'travelHoursMax'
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
			dataIndex : 'prevWkConsecDays'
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
			dataIndex : 'calcFringes'
		}, {
			text : 'Does Not Require Hire Locations',
			minWidth : 220,
			flex : 1,
			hidden : true,
			dataIndex : 'doesNotRequireHireLocations'
		}, {
			text : 'Same Bump On Premium Days',
			minWidth : 220,
			flex : 1,
			hidden : true,
			dataIndex : 'sameBumpOnPremiumDays'
		}, {
			text : 'NDB Allowed',
			minWidth : 100,
			flex : 1,
			hidden : true,
			dataIndex : 'ndbAllowed'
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
		}

		],
		bind : {
			store : '{setUpContractsList}'
		},
		flex : 1
	}, {
		xtype : 'setup-contractsform',
		region : 'south',
		url : 'contractController/saveOrUpdateContract',
		flex : 2,
		maxHeight : 440,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		isCopyBtn : true,
		reference : 'setupContractsForm'
	}

	]
});*/