/**
 * contract-union-deductions detail view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.contractuniondeductions.ContractUnionDeductionDetail',
{
	extend : 'Ext.container.Container',
	xtype : 'setup-contractuniondeductiondetail',
	title : 'Contract-Union-Deductions',
	requires : [
			'Ext.container.Container',
			'CapsPay.view.adminview.setup.contractuniondeductions.ContractUnionDeductionDetailModel',
			'CapsPay.view.adminview.setup.contractuniondeductions.ContractUnionDeductionDetailController',
			'CapsPay.view.adminview.setup.contractuniondeductions.ContractUnionDeductionForm' ],
	controller : 'setup-contractuniondeduction-viewctrl',
	viewModel : {
		type : 'setup-contractuniondeduction-viewmodel'
	},
	// added property to get the grid object and form dynamically
	gridReference : 'contractUnionDeductionGrid',
	formReference : 'contractUnionDeductionForm',
	// End
	layout : {
		type : 'border',
		align : 'stretch',
		pack : 'start'
	},
	items : [
			{
				xtype : 'customgrid',
				// this model name property is used to add column level filter based
				// upon model data type
				modelName : 'CapsPay.model.setup.ContractUnionDeduction',
				reference : 'contractUnionDeductionGrid',
				// titleText : 'Contract-Unions',
				tbar : [
						{
							xtype : 'combo',
							selectOnFocus : true,
							fieldLabel : 'Contract Name',
							cls : 'tbLblCls',
							labelSeparator : '',
							valueField : 'id',
							displayField : 'contractName',
							emptyText : 'Select Contract...',
							reference : 'gridContractUnionDeductionCmb',
							queryMode : 'local',
							maxWidth : 400,
							width : '50%',
							listConfig : {
								minWidth : 300
							},
							bind : {
								store : '{contractList}'
							},
							listeners : {
								select : 'onContractSelect'
							}

						},
						{
							xtype : 'combo',
							selectOnFocus : true,
							fieldLabel : 'Union Local',
							cls : 'tbLblCls',
							labelSeparator : '',
							margin : '0 10 0 10',
							maxWidth : 180,
							emptyText : 'Select...',
							labelWidth:80,
							bind : {
								store : '{setupContractUnionLocals}'
							},
							valueField : 'id',
							displayField : 'value',
							queryMode : 'local',
							name : 'unionLocal',
							width : '25%'
						}],

				columns : [ {
					xtype : 'rownumberer',
					width : 40
				}, {
					text : 'Priority',
					dataIndex : 'priority',
					minWidth : 100,
					flex : 1
				}, {
					text : 'Effective Date',
					dataIndex : 'effectiveDate',
					minWidth : 120,
					flex : 1
				}, {
					text : 'Deduction Type',
					dataIndex : 'deductionType',
					minWidth : 300,
					flex : 1
				}, {
					text : 'Description',
					dataIndex : 'description',
					minWidth : 350,
					flex : 1
				}, {
					text : 'Rate',
					dataIndex : 'rate',
					minWidth : 150,
					flex : 1
				}, {
					text : 'Id Contract',
					dataIndex : 'idContract',
					minWidth : 100,
					hidden : true,
					flex : 1
				}, {
					text : 'YTD Limit',
					dataIndex : 'ytdLimit',
					minWidth : 150,
					flex : 1
				}, {
					text : 'Active',
					dataIndex : 'active',
					minWidth : 100,
					flex : 1
				}

				],
				region : 'center',
				bind : {
					store : '{setupContractUnionDeductions}'
				},
				flex : 1,
				split : true
			},
			{
				xtype : 'setup-contractuniondeductionform',
				url : 'contractUnionDeductionController/saveOrUpdateContractUnionDeduction',// CapsPay.util.Helper.getServicePath()+'Employees.json',
				region : 'south',
				flex : 2,
				maxHeight : 400,
				split : true,
				collapsible : true,
				hideCollapseTool : true,
				header : false,
				reference : 'contractUnionDeductionForm'
			}

	]
});