/**
 * contract-union-deductions detail view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.setup.contractuniondeductions.ContractUnionDeductionDetail',
				{
					extend : 'Ext.container.Container',
					xtype : 'setup-contractuniondeductiondetail',
					title : 'Contract-Union-Deductions',
					requires : [
							'Ext.container.Container',
							'CapsPay.view.setup.contractuniondeductions.ContractUnionDeductionDetailModel',
							'CapsPay.view.setup.contractuniondeductions.ContractUnionDeductionDetailController',
							'CapsPay.view.setup.contractuniondeductions.ContractUnionDeductionForm' ],
					controller : 'setupcontractuniondeductionviewctrl',
					viewModel : {
						type : 'setupcontractuniondeductionviewmodel'
					},
					// added property to get the grid object and form xtype
					// dynamically
					gridObjXtype : 'customgrid',
					formObjXtype : 'contractuniondeductionform',
					// End
					layout : {
						type : 'border',
						align : 'stretch',
						pack : 'start'
					},
					items : [
							{
								xtype : 'customgrid',
								// titleText : 'Contract-Unions',
							/*	tbar : [
										{
											xtype : 'combo',
											fieldLabel : 'Contract Name',
											valueField : 'id',
											displayField : 'contractName',
											emptyText : 'Select Contract...',
											reference : 'gridContractUnionDeductionCmb',
											queryMode : 'local',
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

										}, {
											xtype : 'combo',
											fieldLabel : 'Union Local',
											bind:{
												store:'{setupContractUnionLocals}'
											},
											valueField:'id',
											displayField:'value',
											queryMode:'local',
											name : 'unionLocal',
											width : '25%'
										} ],*/
										
										dockedItems : [ {
											xtype : 'toolbar',
											dock : 'top',
											layout : 'anchor',

											items : [ {
												xtype : 'combo',
												fieldLabel : 'Contract Name',
												valueField : 'id',
												displayField : 'contractName',
												emptyText : 'Select Contract...',
												reference : 'gridContractUnionDeductionCmb',
												queryMode : 'local',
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

											}, {
												xtype : 'combo',
												padding : '5 5 0 0',
												fieldLabel : 'Union Local',
												bind:{
													store:'{setupContractUnionLocals}'
												},
												valueField:'id',
												displayField:'value',
												queryMode:'local',
												name : 'unionLocal',
												width : '25%'
											} ]
										} ],

								// gridSearchEnabled : false,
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
								split : true,
								listeners : {
									itemclick : 'onContractUnionDeductionSelect'
								}
							},
							{
								xtype : 'contractuniondeductionform',
								url : 'contractUnionDeductionController/saveOrUpdateContractUnionDeduction',// CapsPay.util.Helper.getServicePath()+'Employees.json',
								region : 'south',
								flex : 1,
								split : true,
								collapsible : true,
								hideCollapseTool : true,
								header : false,
								reference : 'contractuniondeductionform'
							}

					]
				});