/**
 * contract-union-deductions detail view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.contractuniondeductions.ContractUnionDeduction',
{
	extend : 'Ext.container.Container',
	xtype : 'setup-contractuniondeduction',
	title : 'Contract-Union-Deductions',
	requires : [
			'Ext.container.Container','Ext.grid.filters.Filters',
			'CapsPay.view.adminview.setup.contractuniondeductions.ContractUnionDeductionModel',
			'CapsPay.view.adminview.setup.contractuniondeductions.ContractUnionDeductionController',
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
				enableGridFilter : true,
				// this model name property is used to add column level filter based
				// upon model data type
				modelName : 'CapsPay.model.setup.ContractUnionDeduction',
				reference : 'contractUnionDeductionGrid',
				// titleText : 'Contract-Unions',
				tbar : [
						{
							xtype : 'combo',
							selectOnFocus : true,
							forceSelection : true,
							fieldLabel : 'Contract Name',
							cls : 'tbLblCls',
							labelSeparator : '',
							valueField : 'contractId',
							displayField : 'contractName',
							emptyText : 'Select Contract...',
							reference : 'gridContractNameCmb',
							queryMode : 'local',
							name : 'contractId',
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
							forceSelection : true,
							fieldLabel : 'Union Local',
							cls : 'tbLblCls',
							labelSeparator : '',
							margin : '0 10 0 10',
							maxWidth : 180,
							labelWidth:80,
							bind : {
								store : '{contractUnionComboListByContractId}'
							},
							valueField : 'contractUnionId',
							displayField : 'unionId',
							queryMode : 'local',
							name : 'contractUnionId',
							reference : 'gridContractUnoinLocalCmb',
							emptyText : 'Select Union...',
							width : '25%',
							listeners : {
								change : 'onContractUnionLocalSelect'
							}
						}],

				columns : [ {
					xtype : 'rownumberer',
					width : 40
				}, {
					text : 'Priority',
					dataIndex : 'priority',
					minWidth : 100,
					flex : 1,
					filterField : true 
				}, {
					text : 'Effective Date',
					dataIndex : 'effectiveDate',
//					renderer : Ext.util.Format.dateRenderer('Y-m-d'),
					minWidth : 120,
					flex : 1,
					filterField : true 
				}, {
					text : 'Deduction Type',
					dataIndex : 'deductionType',
					minWidth : 300,
					flex : 1,
					filterField : true 
				}, {
					text : 'Description',
					dataIndex : 'description',
					minWidth : 350,
					flex : 1,
					filterField : true 
				}, {
					text : 'Rate',
					dataIndex : 'calculateRate',
					renderer:  Ext.util.Format.numberRenderer('0.000000'),
					minWidth : 80,
					filterField : true 
				},  {
					text : 'YTD Limit',
					dataIndex : 'capYtdAmount',
					renderer:  Ext.util.Format.numberRenderer('0.00'),
					minWidth : 80,
					filterField : true 
				}, {
					text : 'Active',
					dataIndex : 'isActive',
					minWidth : 80,
					filterField:{
						xtype:'combobox',
						store : [
							['=0', '0'],
							['=1', '1']
						]
					}
				}

				],
				region : 'center',
				bind : {
					store : '{contractUnionDeductionList}'
				},
				flex : 1,
				split : true
			},
			{
				xtype : 'setup-contractuniondeductionform',
				url : 'contractUnionDeductionController/saveOrUpdateContractUnionDeduction',
				region : 'south',
				flex : 2,
				maxHeight : 400,
				split : true,
				collapsible : true,
				hideCollapseTool : true,
				header : false,
				permissionType : 'HgUnionContractDeduction',
				reference : 'contractUnionDeductionForm'
			}

	]
});