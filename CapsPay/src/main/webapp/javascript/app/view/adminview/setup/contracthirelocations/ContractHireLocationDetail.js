/**
 * Setup-contract hire location detail view
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.contracthirelocations.ContractHireLocationDetail',
{
	extend : 'Ext.container.Container',
	xtype : 'setup-contracthirelocationsdetail',
	title : 'Contract Hire Locations',
	requires : [
			'Ext.container.Container',
			'Ext.grid.filters.Filters',
			'CapsPay.view.adminview.setup.contracthirelocations.ContractHireLocationDetailController',
			'CapsPay.view.adminview.setup.contracthirelocations.ContractHireLocationDetailModel',
			'CapsPay.view.adminview.setup.contracthirelocations.ContractHireLocationForm' ],
	controller : 'setup-contracthirelocationsdetail-viewctrl',
	viewModel : {
		type : 'setup-contracthirelocationsdetail-viewmodel'
	},
	//added property to get the grid object and form xtype dynamically
	gridReference : 'contractHireLocationGrid',
	formReference : 'contractHireLocationForm',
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
//		modelName : 'CapsPay.model.setup.ContractHireLocation',
		reference : 'contractHireLocationGrid',
		//titleText : 'Contract Hire Locations',
		autoScroll : true,
		tbar : [ {
			xtype : 'combo',
			selectOnFocus : true,
			fieldLabel : 'Contract Name',
			cls : 'tbLblCls',
			labelSeparator : '',
			valueField : 'id',
			displayField : 'contractName',
			emptyText : 'Select Contract...',
			reference : 'gridContractHireLocationCmb',
			queryMode : 'local',
			width : '50%',
			maxWidth:400,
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
		columns : [ {
			xtype : 'rownumberer',
			width : 40
		}, {
			text : 'Loc Code',
			width : 100,
			flex : 1,
			dataIndex : 'hireLocationCode'
		}, {
			text : 'Loc Name',
			flex : 1,
			dataIndex : 'hireLocationName'
		}, {
			text : 'IdUnionJurisdiction',
			width : 100,
			hidden : true,
			dataIndex : 'id'
		}, {
			text : 'IdContractLocation',
			width : 100,
			hidden : true,
			dataIndex : 'idContract'
		}, {
			text : 'Update Count',
			width : 130,
			hidden : true,
			dataIndex : 'updateCount'
		} ],
		bind : {
			store : '{setupContractHireLocationsList}'
		},
		flex : 1,
		listeners : {
			selectionchange : 'onContractHireLocationSelect'
		}
	}, {
		xtype : 'setup-contracthirelocationform',
		region : 'south',
		url : '',
		flex : 1,
		maxHeight : 140,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		isCopyBtn : false,
		reference : 'contractHireLocationForm'
	}

	]
});