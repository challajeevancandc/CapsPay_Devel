/**
 * Setup-contract hire location detail view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.contracthirelocations.ContractHireLocation', {
	extend : 'Ext.form.Panel',
	xtype : 'setup-contracthirelocations',
	title : 'Contract Hire Locations',
	requires : ['Ext.container.Container', 'Ext.grid.filters.Filters', 'CapsPay.view.adminview.setup.contracthirelocations.ContractHireLocationController', 'CapsPay.view.adminview.setup.contracthirelocations.ContractHireLocationModel',
			'CapsPay.view.adminview.setup.contracthirelocations.ContractHireLocationForm'],
	controller : 'setup-contracthirelocations-viewctrl',
	viewModel : {
		type : 'setup-contracthirelocations-viewmodel'
	},
	// added property to get the grid object and form xtype dynamically
	gridReference : 'contractHireLocationGrid',
	formReference : 'contractHireLocationForm',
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
		modelName : 'CapsPay.model.setup.ContractHireLocation',
		reference : 'contractHireLocationGrid',
		// titleText : 'Contract Hire Locations',
		autoScroll : true,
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
			reference : 'contractNameCombo',
			queryMode : 'local',
			width : '50%',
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

		}],
		selModel : {
			mode : 'MULTI'
		},
		columns : [{
			xtype : 'rownumberer',
			width : 40
		}, {
			text : 'ContractHireLocationId',
			width : 100,
			hidden : true,
			dataIndex : 'contractHireLocationId'
		}, {
			text : 'HireLocation Id',
			width : 100,
			hidden : true,
			dataIndex : 'hireLocationId'
		}, {
			text : 'Loc Code',
			width : 100,
			flex : 1,
			dataIndex : 'hireLocationCode',
			filterField : true
		}, {
			text : 'Loc Name',
			flex : 1,
			dataIndex : 'hireLocationName',
			filterField : true
		}, {
			text : 'ContractId',
			width : 100,
			hidden : true,
			dataIndex : 'contractId'
		}, {
			text : 'Update Count',
			width : 130,
			hidden : true,
			dataIndex : 'updateCount'
		}],
		bind : {
			store : '{setupContractHireLocationsList}'
		},
		flex : 1
	}, {
		xtype : 'setup-contracthirelocationform',
		region : 'south',
		url : 'contractHireLocationController/saveOrUpdateContractHireLocation',
		flex : 1,
		maxHeight : 140,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		isCopyBtn : false,
		permissionType : 'HgContractHireLocation',
		reference : 'contractHireLocationForm'
	}

	]
});