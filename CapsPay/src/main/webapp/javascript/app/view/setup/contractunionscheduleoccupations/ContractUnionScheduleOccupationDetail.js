/**
 * Admin's setup - Contract Union Schedule Occupation detail view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.setup.contractunionscheduleoccupations.ContractUnionScheduleOccupationDetail',
				{
					extend : 'Ext.container.Container',
					xtype : 'setup-contractunionscheduleoccupationdetail',
					title : 'Contract-Union-Schedule-Occs',
					requires : [
							'Ext.container.Container',
							'CapsPay.view.setup.contractunionscheduleoccupations.ContractUnionScheduleOccupationDetailModel',
							'CapsPay.view.setup.contractunionscheduleoccupations.ContractUnionScheduleOccupationDetailController',
							'CapsPay.view.setup.contractunionscheduleoccupations.ContractUnionScheduleOccupationForm' ],
					controller : 'setup-contractunionscheduleoccupation-viewctrl',
					viewModel : {
						type : 'setup-contractunionscheduleoccupation-viewmodel'
					},
					// added property to get the grid object and form
					// dynamically
					gridReference : 'contractUnionScheduleOccupationGrid',
					formReference : 'contractUnionScheduleOccupationForm',
					// End
					layout : {
						type : 'border',
						align : 'stretch',
						pack : 'start'
					},
					items : [
							{
								xtype : 'customgrid',
								reference : 'contractUnionScheduleOccupationGrid',
								tbar : [
										{
											xtype : 'combo',
											fieldLabel : 'Contract Name',
											valueField : 'id',
											displayField : 'contractName',
											emptyText : 'Select Contract...',
											reference : 'gridContractUnionScheduleOccsCmb',
											queryMode : 'local',
											width : '40%',
											maxWidth : 300,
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
											fieldLabel : 'Union Local',
											bind : {
												store : '{setupContractUnionLocalList}'
											},
											valueField : 'id',
											displayField : 'value',
											queryMode : 'local',
											name : 'unionLocal',
											emptyText : 'Select Union...',
											maxWidth : 200,
											labelWidth : 80,
											width : '25%',
											listeners : {
												select : 'onContractUnionLocalSelect'
											}
										},
										{
											xtype : 'combo',
											fieldLabel : 'Schedule',
											bind : {
												store : '{setupContractUnionLocalScheduleList}'
											},
											valueField : 'id',
											displayField : 'value',
											queryMode : 'local',
											name : 'schedule',
											emptyText : 'Select Schedule...',
											maxWidth : 200,
											labelWidth : 70,
											width : '25%',
											listeners : {
												select : 'onContractUnionLocalScheduleSelect'
											}
										}, {
											xtype : 'checkbox',
											fieldLabel : 'Is Active',
											maxWidth : 80,
											labelWidth : 60,
											inputValue : 1,
											uncheckedValue : 0,
											checked : true,
											name : 'isActive'
										}, {
											xtype : 'tbseparator'
										} ],

								columns : [ {
									xtype : 'rownumberer',
									width : 40
								}, {
									text : 'IdScheduleOccupation',
									dataIndex : 'id',
									hidden : true,
									// flex : 1,
									minWidth : 150
								}, {
									text : 'IdSchedule',
									dataIndex : 'idSchedule',
									hidden : true,
									// flex : 1,
									minWidth : 100
								}, {
									text : 'Update Count',
									dataIndex : 'updateCount',
									minWidth : 100,
									// flex : 1,
									hidden : true
								}, {
									text : 'Occ Code',
									dataIndex : 'occCode',
									// flex : 1,
									minWidth : 120
								}, {
									text : 'Description',
									dataIndex : 'description',
									flex : 1,
									minWidth : 350
								},

								{
									text : 'Gty Days',
									dataIndex : 'gtyDays',
									// flex:1,
									minWidth : 100
								}, {
									text : 'Gty Hours',
									dataIndex : 'gtyHours',
									// flex:1,
									minWidth : 100
								}, {
									text : 'Dist Gty Hours',
									dataIndex : 'distGtyHours',
									// flex:1,
									hidden : true,
									minWidth : 120
								}, {
									text : 'Dist Gty Days',
									dataIndex : 'distGtyDays',
									// flex:1,
									hidden : true,
									minWidth : 120
								}, {
									text : 'Am Occ Code',
									dataIndex : 'amOccCode',
									minWidth : 120,
									// flex : 1,
									hidden : true
								}, {
									text : 'Calc Prod Fee',
									dataIndex : 'isCalcProdFee',
									minWidth : 120,
									// flex : 1,
									hidden : true
								}, {
									text : 'WComp Code',
									dataIndex : 'wcompCode',
									minWidth : 100
								}, {
									text : 'WComp Override',
									dataIndex : 'wcompOverride',
									minWidth : 120,
									hidden : true
								}, {
									text : 'Union Occupation Code',
									dataIndex : 'unionOccupationCode',
									minWidth : 150
								}, {
									text : 'Active',
									dataIndex : 'isActive',
									minWidth : 100
								},

								{
									text : 'Talent',
									dataIndex : 'isTalent',
									hidden : true,
									minWidth : 100
								}, {
									text : 'UpdateUser',
									dataIndex : 'updateUser',
									hidden : true,
									minWidth : 100
								} ],
								region : 'center',
								bind : {
									store : '{setupContractUnionScheduleOccupationList}'
								},
								flex : 1,
								split : true
							},
							{
								xtype : 'setup-contractunionscheduleoccupationform',
								url : 'contractUnionScheduleOccController/saveOrUpdateContractUnionScheduleOccupation',// CapsPay.util.Helper.getServicePath()+'Employees.json',
								region : 'south',
								flex : 1,
								split : true,
								collapsible : true,
								hideCollapseTool : true,
								header : false,
								reference : 'contractUnionScheduleOccupationForm'
							}

					]
				});