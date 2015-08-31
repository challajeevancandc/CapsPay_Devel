/**
 * contract-union-benefit detail view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.contractunionbenefits.ContractUnionBenefitDetail',
{
	extend : 'Ext.container.Container',
	xtype : 'setup-contractunionbenefitdetail',
	title : 'Contract-Union-BenefitGroups',
	requires : [
			'Ext.container.Container',
			'CapsPay.view.adminview.setup.contractunionbenefits.ContractUnionBenefitDetailModel',
			'CapsPay.view.adminview.setup.contractunionbenefits.ContractUnionBenefitDetailController',
			'CapsPay.view.adminview.setup.contractunionbenefits.ContractUnionBenefitForm' ],
	controller : 'setup-contractunionbenefit-viewctrl',
	viewModel : {
		type : 'setup-contractunionbenefit-viewmodel'
	},
	// added property to get the grid object and form xtype
	// dynamically
	gridObjXtype : 'customgrid',
	formObjXtype : 'contractunionbenefitform',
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
				modelName : 'CapsPay.model.setup.ContractUnionBenefit',
				//titleText : 'Contract-Union-BenefitGroups',
				
				  tbar : [ { xtype : 'combo',
						selectOnFocus : true, 
					  fieldLabel : 'Contract Name', 
					  cls : 'tbLblCls',
					  labelSeparator : '',
					  valueField : 'id',
					  displayField : 'contractName', 
					  emptyText : 'Select Contract...', 
					  reference : 'gridContractUnionBenefitCmb', 
					  queryMode : 'local', 
					  width : '50%',
						maxWidth:450,
						listConfig : {
							minWidth : 300
						},
						  bind : { 
							  store :  '{contractList}' 
						  }, 
						 listeners : { 
							 select : 'onContractSelect'
						}
				   }, { 
					   xtype : 'combo',
						selectOnFocus : true, 
					   fieldLabel : 'Union Local',
					   cls : 'tbLblCls',
					   labelSeparator : '',
					   labelWidth:80,
					   margin : '0 0 0 10',
//					   bind:{
//						   store:'{setupContractUnionLocals}' 
//					  },
					  valueField:'id', 
					  displayField:'value',
					  queryMode:'local', 
					  name : 'unionLocal', 
					  maxWidth:250,
					  width : '25%' 
				}],
					  
				 

		/*		dockedItems : [ {
					xtype : 'toolbar',
					dock : 'top',
					layout : 'anchor',

					items : [
							{
								xtype : 'combo',
														selectOnFocus : true,
								fieldLabel : 'Contract Name',
								valueField : 'id',
								displayField : 'contractName',
								emptyText : 'Select Contract...',
								reference : 'gridContractUnionBenefitCmb',
								queryMode : 'local',
								width : '50%',
								maxWidth:450,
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
								padding : '5 5 0 0',
								fieldLabel : 'Union Local',
								bind : {
									store : '{setupContractUnionLocals}'
								},
								valueField : 'id',
								displayField : 'value',
								queryMode : 'local',
								name : 'unionLocal',
								width : '25%',
								maxWidth:250
							} ]
				} ],*/

				// gridSearchEnabled : false,
				columns : [ {
					xtype : 'rownumberer',
					width : 40
				}, {
					text : 'Effective Date',
					dataIndex : 'effectiveDate',
					minWidth : 100,
					flex : 1
				}, {
					text : 'Bnefit Group',
					dataIndex : 'benefitGroup',
					minWidth : 120,
					flex : 1
				},
				{
					text : 'Description',
					dataIndex : 'description',
					minWidth : 350,
					flex : 1
				},
				{
					text : 'Union Code',
					dataIndex : 'unionCode',
					minWidth : 100,
					flex : 1
				},
				{
					text : 'Rate Group',
					dataIndex : 'RateGroup',
					minWidth : 100,
					flex : 1
				},
				{
					text : 'Production Code',
					dataIndex : 'productionCode',
					minWidth : 150,
					flex : 1
				}
				],
				region : 'center',
				bind : {
					store : '{setupContractUnionBenefitGroups}'
				},
				flex : 1,
				split : true,
				listeners : {
					itemclick : 'onContractUnionBenefitGroupSelect'
				}
			},
			{
				xtype : 'setup-contractunionbenefitform',
				url : 'contractUnionBenefitController/saveOrUpdateContractUnionBenefit',// CapsPay.util.Helper.getServicePath()+'Employees.json',
				region : 'south',
				flex : 1,
				maxHeight : 170,
				split : true,
				collapsible : true,
				hideCollapseTool : true,
				header : false,
				reference : 'contractunionbenefitform'
			}

	]
});