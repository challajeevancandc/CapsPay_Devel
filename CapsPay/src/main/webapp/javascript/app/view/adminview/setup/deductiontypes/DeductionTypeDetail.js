/**
 * Admin's setup - DeductionType detail view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.deductiontypes.DeductionTypeDetail', {
	extend : 'Ext.container.Container',
	xtype : 'setup-deductiontypedetail',
	title : 'Deduction Types',
	requires : [ 'Ext.container.Container', 'Ext.grid.filters.Filters',
			'CapsPay.view.adminview.setup.deductiontypes.DeductionTypeDetailController',
			'CapsPay.view.adminview.setup.deductiontypes.DeductionTypeDetailModel',
			'CapsPay.view.adminview.setup.deductiontypes.DeductionTypeForm' ],
	controller : 'setup-deductiontypedetail-viewctrl',
	viewModel : {
		type : 'setup-deductiontypedetail-viewmodel'
	},
	// added property to get the grid object and form 
	// dynamically
	gridReference : 'deductionTypeGrid',
	formReference : 'deductionTypeForm',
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
		modelName : 'CapsPay.model.setup.DeductionType',
		//enablePaging:{storeName : '{setupDeductionTypeList}'},
//		titleText : 'Deduction Types',
		reference : 'deductionTypeGrid',
		columns : [ {
			xtype : 'rownumberer',
			width : 40
		}, {
			text : 'IdDeduction Type',
			hidden : true,
			minWidth : 200,
			//flex : 1,
			dataIndex : 'id'
		}, {
			text : 'Deduction Type',
			minWidth : 150,
			// flex : 1,
			dataIndex : 'deductionType'
		}, {
			text : 'Deduction Class',
			minWidth : 150,
			// flex : 1,
			dataIndex : 'deductionClass'
		}, {
			text : 'Short Description',
			minWidth : 200,
			// flex : 1,
			dataIndex : 'shortDescription'
		}, {
			text : 'CapWorkPeriodAmt',
			minWidth : 200,
			hidden : true,
			// flex : 1,
			dataIndex : 'capWorkPeriodAmt'
		}, {
			text : 'Calc Rate',
			minWidth : 100,
			// flex : 1,
			dataIndex : 'calcRate'
		}, {
			text : 'Calc On',
			minWidth : 100,
			// flex : 1,
			dataIndex : 'calcOn'
		}, {
			text : 'Calc By',
			minWidth : 100,
			// flex : 1,
			dataIndex : 'calcBy'
		}, {
			text : 'Payable Account',
			minWidth : 200,
			// flex : 1,
			dataIndex : 'payableAccount'
		}, {
			text : 'Description',
			minWidth : 200,
			flex : 1,
			dataIndex : 'description'
		}, {
			text : 'IdDeductionClass',
			minWidth : 150,
			hidden : true,
			//flex : 1,
			dataIndex : 'idDeductionClass'
		}, {
			text : 'CapLifetimeAmt',
			minWidth : 150,
			hidden : true,
			//flex : 1,
			dataIndex : 'capLifetimeAmt'
		}, {
			text : 'CapYtdAmt',
			minWidth : 150,
			hidden : true,
			//flex : 1,
			dataIndex : 'capYtdAmt'
		}, {
			text : 'CapMonthAmt',
			minWidth : 150,
			hidden : true,
			//flex : 1,
			dataIndex : 'capMonthAmt'
		}, {
			text : 'CapCheckAmt',
			minWidth : 150,
			hidden : true,
			//flex : 1,
			dataIndex : 'capCheckAmt'
		}, {
			text : 'IsUnionDeduction',
			minWidth : 150,
			hidden : true,
			//flex : 1,
			dataIndex : 'isUnionDeduction'
		}, {
			text : 'IsBillableDeduction',
			minWidth : 150,
			hidden : true,
			//flex : 1,
			dataIndex : 'isBillableDeduction'
		}, {
			text : 'IsAllowForBatch',
			minWidth : 150,
			hidden : true,
			//flex : 1,
			dataIndex : 'isAllowForBatch'
		}, {
			text : 'IsAllowForTc',
			minWidth : 150,
			hidden : true,
			//flex : 1,
			dataIndex : 'isAllowForTc'
		}, {
			text : 'IsDGAEmployeePension',
			minWidth : 200,
			hidden : true,
			//flex : 1,
			dataIndex : 'isDGAEPension'
		}, {
			text : 'Update User',
			minWidth : 130,
			hidden : true,
			// flex : 1,
			dataIndex : 'updateUser'
		}, {
			text : 'updateDateTime',
			minWidth : 130,
			hidden : true,
			// flex : 1,
			dataIndex : 'UpdateDateTime'
		}, {
			text : 'Update Count',
			minWidth : 130,
			hidden : true,
			// flex : 1,
			dataIndex : 'updateCount'
		} ],
		bind : {
			store : '{setupDeductionTypeList}'
		},
		flex : 1
	}, {
		xtype : 'setup-deductiontypeform',
		region : 'south',
		url : '',
		flex : 3,
		maxHeight : 330,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		isCopyBtn : false,
		reference : 'deductionTypeForm'
	} ]
});