/**
 * contract-union-benefit detail view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.contractunionbenefits.ContractUnionBenefit',
{
	extend : 'Ext.container.Container',
	xtype : 'setup-contractunionbenefit',
	title : 'Contract-Union-BenefitGroups',
	requires : [
			'Ext.container.Container',
			'CapsPay.view.adminview.setup.contractunionbenefits.ContractUnionBenefitModel',
			'CapsPay.view.adminview.setup.contractunionbenefits.ContractUnionBenefitController',
			'CapsPay.view.adminview.setup.contractunionbenefits.ContractUnionBenefitForm' ],
	controller : 'setup-contractunionbenefit-viewctrl',
	viewModel : {
		type : 'setup-contractunionbenefit-viewmodel'
	},
	
	// added property to get the grid object and form dynamically
	gridReference : 'contractUnionBenefitGrid',
	formReference : 'contractUnionBenefitForm',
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
				reference : 'contractUnionBenefitGrid',
				// this model name property is used to add
				// column level filter based
				// upon model data type
				modelName : 'CapsPay.model.setup.ContractUnionBenefit',
				tbar : [ {
					xtype : 'combo',
					selectOnFocus : true,
					fieldLabel : 'Contract Name',
					cls : 'tbLblCls',
					labelSeparator : '',
					valueField : 'contractId',
					displayField : 'contractName',
					emptyText : 'Select Contract...',
					forceSelection : true,
					reference : 'contractNameCombo',
					queryMode : 'local',
					width : '50%',
					maxWidth : 450,
					listConfig : {
						minWidth : 300
					},
					bind : {
						store : '{contractList}'
					},
					name : 'contractId',
					listeners : {
						select : 'onContractSelect'
					}
				}, {
					xtype : 'combo',
					selectOnFocus : true,
					fieldLabel : 'Union Local',
					cls : 'tbLblCls',
					labelSeparator : '',
					labelWidth : 80,
					margin : '0 0 0 10',
				    bind:{
					 store:'{contractUnionComboListByContractId}'
					},
					valueField : 'contractUnionId',
					displayField : 'unionId',
					queryMode : 'local',
					forceSelection : true,
					reference : 'unionLocalCombo',
					maxWidth : 250,
					width : '25%',
					name : 'contractUnionId',
					listeners : {
						change : 'onUnionLocalSelect'
					}
				} ],

				
				columns : [ {
					xtype : 'rownumberer',
					resizable : true,
					minWidth : 40
				}, {
					text : 'Contract Union Benefit Id',
					dataIndex : 'contractUnionBenefitId',
					minWidth : 100,
					hidden : true,
					flex : 1
				}, {
					text : 'Contract Union Id',
					dataIndex : 'contractUnionId',
					minWidth : 100,
					hidden : true,
					flex : 1
				}, {
					text : 'Benefit Group Id',
					dataIndex : 'benefitGroupId',
					minWidth : 100,
					hidden : true,
					flex : 1
				}, {
					text : 'Effective Date',
					dataIndex : 'effectiveDate',
					minWidth : 100,
					flex : 1,
					filterField : true
				}, {
					text : 'Bnefit Group',
					dataIndex : 'benefitGroup',
					minWidth : 120,
					flex : 1,
					filterField : true
				}, {
					text : 'Description',
					dataIndex : 'description',
					minWidth : 350,
					flex : 1,
					filterField : true
				}, {
					text : 'Union Code',
					dataIndex : 'unionCode',
					minWidth : 100,
					flex : 1,
					filterField : true
				}, {
					text : 'Rate Group',
					dataIndex : 'rateGroup',
					minWidth : 100,
					flex : 1,
					filterField : true
				}, {
					text : 'Production Code',
					dataIndex : 'productionCode',
					minWidth : 150,
					flex : 1,
					filterField : true
				} ],
				region : 'center',
				bind : {
					store : '{setupContractUnionBenefitList}'
				},
				flex : 1,
				split : true
			},
			{
				xtype : 'setup-contractunionbenefitform',
				url : 'contractUnionBenefitController/saveOrUpdateContractUnionBenefit',
				region : 'south',
				flex : 1,
				maxHeight : 170,
				split : true,
				collapsible : true,
				hideCollapseTool : true,
				header : false,
				permissionType : 'HgUnionContractBenefitGroup',
				reference : 'contractUnionBenefitForm'
			}

	]
});