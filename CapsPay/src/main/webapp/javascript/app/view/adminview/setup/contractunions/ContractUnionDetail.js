/**
 * contract-unions detail view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.contractunions.ContractUnionDetail', {
	extend : 'Ext.container.Container',
	xtype : 'setup-contractuniondetail',
	title : 'Contract-Unions',
	requires : [ 'Ext.container.Container',
			'CapsPay.view.adminview.setup.contractunions.ContractUnionDetailModel',
			'CapsPay.view.adminview.setup.contractunions.ContractUnionDetailController',
			'CapsPay.view.adminview.setup.contractunions.ContractUnionForm' ],
	controller : 'setup-contractunion-viewctrl',
	viewModel : {
		type : 'setup-contractunion-viewmodel'
	},
	// added property to get the grid object and form xtype dynamically
	gridReference : 'contractUnionGrid',
	formReference : 'contractUnionForm',
	// End
	layout : {
		type : 'border',
		align : 'stretch',
		pack : 'start'
	},
	items : [ {
		xtype : 'customgrid',
		// this model name property is used to add column level filter based
		// upon model data type
		modelName : 'CapsPay.model.setup.ContractUnion',
		reference : 'contractUnionGrid',
		// titleText : 'Contract-Unions',
		tbar : [ {
			xtype : 'combo',
			selectOnFocus : true,
			fieldLabel : 'Contract Name',
			cls : 'tbLblCls',
			labelSeparator : '',
			valueField : 'id',
			displayField : 'contractName',
			emptyText : 'Select Contract...',
			reference : 'gridContractUnionCmb',
			queryMode : 'local',
			width : '60%',
			maxWidth : 400,
			listConfig : {
				minWidth : 300
			},
			bind : {
				store : '{contractList}'
			},
			listeners : {
				select : 'onContractSelect'
			}

		} ],

		// gridSearchEnabled : false,
		columns : [ {
			xtype : 'rownumberer',
			width : 40
		}, {
			text : 'Idunioncontract',
			dataIndex : 'id',
			minWidth : 150,
			hidden : true,
			flex : 1
		}, {
			text : 'Update Count',
			dataIndex : 'updateCount',
			minWidth : 100,
			hidden : true,
			flex : 1
		}, {
			text : 'Union Id',
			dataIndex : 'unionId',
			minWidth : 200,
			flex : 1
		}, {
			text : 'Description',
			dataIndex : 'description',
			minWidth : 350,
			flex : 1
		}, {
			text : 'Parent Union',
			dataIndex : 'parentUnion',
			minWidth : 150,
			hidden : true,
			flex : 1
		}, {
			text : 'Id Contract',
			dataIndex : 'idContract',
			minWidth : 100,
			hidden : true,
			flex : 1
		}, {
			text : 'IdUnionLocal',
			dataIndex : 'idUnionLocal',
			minWidth : 150,
			hidden : true,
			flex : 1
		} ],
		region : 'center',
		bind : {
			store : '{setupContractUnions}'
		},
		flex : 1,
		split : true
	}, {
		xtype : 'setup-contractunionform',
		url : 'contractUnionController/saveOrUpdateContractUnion',// CapsPay.util.Helper.getServicePath()+'Employees.json',
		region : 'south',
		flex : 1,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		reference : 'contractUnionForm'
	}

	]
});