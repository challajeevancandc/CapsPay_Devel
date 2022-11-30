/**
 * contract-unions detail view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.contractunions.ContractUnion', {
	extend : 'Ext.form.Panel',
	xtype : 'setup-contractunion',
	title : 'Contract-Unions',
	requires : ['Ext.container.Container', 'CapsPay.view.adminview.setup.contractunions.ContractUnionModel', 'CapsPay.view.adminview.setup.contractunions.ContractUnionController', 'CapsPay.view.adminview.setup.contractunions.ContractUnionForm'],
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
	items : [{
		xtype : 'customgrid',
		enableGridFilter : true,
		// this model name property is used to add column level filter based
		// upon model data type
		modelName : 'CapsPay.model.setup.ContractUnion',
		reference : 'contractUnionGrid',
		// titleText : 'Contract-Unions',
		tbar : [{
			xtype : 'combo',
			selectOnFocus : true,
			fieldLabel : 'Contract Name',
			cls : 'tbLblCls',
			labelSeparator : '',
			valueField : 'contractId',
			displayField : 'contractName',
			forceSelection : true,
			emptyText : 'Select Contract...',
			reference : 'gridContractNameCombo',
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
				select : 'onGridContractNameSelect'
			}

		}],

		// gridSearchEnabled : false,
			selModel : {
			mode : 'MULTI'
			},
		columns : [{
			xtype : 'rownumberer',
			resizable : true,
			minWidth : 40
		}, {
			text : 'contractUnionId',
			dataIndex : 'contractUnionId',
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
			flex : 1,
			filterField : true
		}, {
			text : 'Description',
			dataIndex : 'description',
			minWidth : 350,
			flex : 1,
			filterField : true
		}, {
			text : 'Parent Union',
			dataIndex : 'parentUnion',
			minWidth : 150,
			hidden : true,
			flex : 1
		}, {
			text : 'Contract Id',
			dataIndex : 'contractId',
			minWidth : 100,
			hidden : true,
			flex : 1
		}, {
			text : 'UnionLocalId',
			dataIndex : 'unionLocalId',
			minWidth : 150,
			hidden : true,
			flex : 1
		}],
		region : 'center',
		bind : {
			store : '{setupContractUnionList}'
		},
		flex : 1,
		split : true
	}, {
		xtype : 'setup-contractunionform',
		url : 'contractUnionController/saveOrUpdateContractUnion',
		region : 'south',
		flex : 1,
		maxHeight : 150,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		isMoveBtn : true,
		isCopyBtn : true,
		permissionType : 'HgUnionContract',
		reference : 'contractUnionForm'
	}

	]
});