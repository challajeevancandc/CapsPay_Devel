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
									valueField : 'id',
									displayField : 'contractName',
									emptyText : 'Select Contract...',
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
									// bind:{
									// store:'{setupContractUnionLocals}'
									// },
									valueField : 'id',
									displayField : 'value',
									queryMode : 'local',
									name : 'unionLocal',
									maxWidth : 250,
									width : '25%'
								} ],

								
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
								}, {
									text : 'Description',
									dataIndex : 'description',
									minWidth : 350,
									flex : 1
								}, {
									text : 'Union Code',
									dataIndex : 'unionCode',
									minWidth : 100,
									flex : 1
								}, {
									text : 'Rate Group',
									dataIndex : 'rateGroup',
									minWidth : 100,
									flex : 1
								}, {
									text : 'Production Code',
									dataIndex : 'productionCode',
									minWidth : 150,
									flex : 1
								} ],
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