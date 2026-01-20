/**
 * Admin's setup - DeductionType detail view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.deductiontypes.DeductionType', {
	extend : 'Ext.form.Panel',
	xtype : 'setup-deductiontype',
	title : 'Deduction Types',
	requires : ['Ext.container.Container', 'Ext.grid.filters.Filters', 'CapsPay.view.adminview.setup.deductiontypes.DeductionTypeController', 'CapsPay.view.adminview.setup.deductiontypes.DeductionTypeModel', 'CapsPay.view.adminview.setup.deductiontypes.DeductionTypeForm'],
	controller : 'setup-deductiontype-viewctrl',
	viewModel : {
		type : 'setup-deductiontype-viewmodel'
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
	items : [{
		region : 'center',
		xtype : 'customgrid',
		enableGridFilter : true,
		// this model name property is used to add column level filter based
		// upon model data type
		modelName : 'CapsPay.model.setup.DeductionType',
		// enablePaging:{storeName : '{setupDeductionTypeList}'},
		// titleText : 'Deduction Types',
		reference : 'deductionTypeGrid',
		tbar : [{
			xtype : 'combo',
			selectOnFocus : true,
			fieldLabel : 'Deduction Class',
			cls : 'tbLblCls',
			labelSeparator : '',
			valueField : 'deductionClassId',
			displayField : 'description',
			reference : 'gridDeductionClassCmb',
			queryMode : 'local',
			name : 'deductionClassId',
			width : '50%',
			maxWidth : 400,
			listConfig : {
				minWidth : 300
			},
			bind : {
				store : '{deductionClassList}'
			},
			listeners : {
				select : 'onDeductionClassSelect'
			}

		}],
		columns : [{
			xtype : 'rownumberer',
			width : 40
		}, {
			text : 'Deduction Type Id',
			hidden : true,
			minWidth : 200,
			dataIndex : 'deductionTypeId'
		}, {
			text : 'Deduction Type',
			minWidth : 150,
			dataIndex : 'deductionType',
			filterField : true
		}, {
			text : 'Deduction Class',
			minWidth : 150,
			dataIndex : 'deductionClass',
			filterField : true
		}, {
			text : 'Short Description',
			minWidth : 200,
			dataIndex : 'shortDescription',
			filterField : true
		}, {
			text : 'CapWorkPeriodAmt',
			minWidth : 200,
			hidden : true,
			dataIndex : 'capWorkPeriodAmount',
			renderer : Ext.util.Format.numberRenderer('0.00'),
			filterField : true
		}, {
			text : 'Calc Rate',
			minWidth : 100,
			dataIndex : 'calculateRate',
			renderer : Ext.util.Format.numberRenderer('0.000000'),
			filterField : true
		}, {
			text : 'Calc On',
			minWidth : 100,
			dataIndex : 'calculateOn',
			filterField : true
		}, {
			text : 'Calc By',
			minWidth : 100,
			dataIndex : 'calculateBy',
			filterField : true
		}, {
			text : 'Payable Account',
			minWidth : 200,
			dataIndex : 'payableAccount',
			filterField : true
		}, {
			text : 'GL Debit Account',
			minWidth : 200,
			dataIndex : 'glDebitAccount',
			filterField : true
		}, {
			text : 'GL Credit Account',
			minWidth : 200,
			dataIndex : 'glCreditAccount',
			filterField : true
		}, {
			text : 'Description',
			minWidth : 200,
			flex : 1,
			dataIndex : 'description',
			filterField : true
		}, {
			text : 'DeductionClass Id',
			minWidth : 150,
			hidden : true,
			dataIndex : 'deductionClassId'
		}, {
			text : 'CapLifeTimeAmt',
			minWidth : 150,
			hidden : true,
			dataIndex : 'capLifeTimeAmount',
			renderer : Ext.util.Format.numberRenderer('0.00')
		}, {
			text : 'CapYtdAmt',
			minWidth : 150,
			hidden : true,
			dataIndex : 'capYtdAmount',
			renderer : Ext.util.Format.numberRenderer('0.00')
		}, {
			text : 'CapMonthAmt',
			minWidth : 150,
			hidden : true,
			dataIndex : 'capMonthAmount',
			renderer : Ext.util.Format.numberRenderer('0.00')
		}, {
			text : 'CapCheckAmt',
			minWidth : 150,
			hidden : true,
			dataIndex : 'capCheckAmount',
			renderer : Ext.util.Format.numberRenderer('0.00')
		}, {
			text : 'IsUnionDeduction',
			minWidth : 150,
			hidden : true,
			dataIndex : 'isUnionDeduction'
		}, {
			text : 'IsBillableDeduction',
			minWidth : 150,
			hidden : true,
			dataIndex : 'isBillableDeduction'
		}, {
			text : 'IsAllowForBatch',
			minWidth : 150,
			hidden : true,
			dataIndex : 'isAllowForBatch'
		}, {
			text : 'IsAllowForTc',
			minWidth : 150,
			hidden : true,
			dataIndex : 'isAllowForTc'
		}, {
			text : 'IsDGAEmployeePension',
			minWidth : 200,
			hidden : true,
			dataIndex : 'isDgaEmployeePension'
		}, {
			text : 'Agent Fee',
			minWidth : 100,
			hidden : true,
			dataIndex : 'isAgentFee'
		}, {
			text : '401K',
			minWidth : 100,
			hidden : true,
			dataIndex : 'is401kDeduction'
		}, {
			text : 'Update User',
			minWidth : 130,
			hidden : true,
			dataIndex : 'updateUser'
		}, {
			text : 'updateDateTime',
			minWidth : 130,
			hidden : true,
			dataIndex : 'updateDatetime'
		}, {
			text : 'Update Count',
			minWidth : 130,
			hidden : true,
			dataIndex : 'updateCount'
		} ,{
			text : 'W2 Code',
			minWidth : 130,
			hidden : true,
			dataIndex : 'w2Code'
		}, {
			text : 'AICP 401K',
			minWidth : 100,
			hidden : true,
			dataIndex : 'isAicp401k' 
		}, {
            text : 'Active',
            minWidth : 80,
            hidden : true,
            dataIndex : 'isActive'
        }],
		bind : {
			store : '{setupDeductionTypeList}'
		},
		flex : 1
	}, {
		xtype : 'setup-deductiontypeform',
		region : 'south',
		url : 'deductionTypeController/saveOrUpdateDeductionType',
		flex : 3,
		maxHeight : 330,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		isCopyBtn : false,
		permissionType : 'PrDeductionType',
		reference : 'deductionTypeForm'
	}]
});