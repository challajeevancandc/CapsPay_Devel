/**
 * Admin's setup - Contract Union Schedule Occupation Scale detail view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.setup.contractunionscheduleoccupationscale.ContractUnionScheduleOccupationScaleDetail',
				{
					extend : 'Ext.container.Container',
					xtype : 'setup-contractunionscheduleoccupationscaledetail',
					title : 'Contract-Union-Schedule-Occ-Scale',
					requires : [
							'Ext.container.Container',
							'CapsPay.view.setup.contractunionscheduleoccupationscale.ContractUnionScheduleOccupationScaleDetailModel',
							'CapsPay.view.setup.contractunionscheduleoccupationscale.ContractUnionScheduleOccupationScaleDetailController',
							'CapsPay.view.setup.contractunionscheduleoccupationscale.ContractUnionScheduleOccupationScaleForm' ],
					controller : 'setup-contractunionscheduleoccupationscale-viewctrl',
					viewModel : {
						type : 'setup-contractunionscheduleoccupationscale-viewmodel'
					},
					// added property to get the grid object and form
					// dynamically
					gridReference : 'contractUnionScheduleOccupationScaleGrid',
					formReference : 'contractUnionScheduleOccupationScaleForm',
					// End
					layout : {
						type : 'border',
						align : 'stretch',
						pack : 'start'
					},
					items : [
							{
								xtype : 'customgrid',
								reference : 'contractUnionScheduleOccupationScaleGrid',
								tbar : [
										{
											xtype : 'combo',
											fieldLabel : 'Contract Name',
											valueField : 'id',
											displayField : 'contractName',
											emptyText : 'Select Contract...',
											reference : 'gridContractUnionScheduleOccScaleCmb',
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
											emptyText : 'Select Union...',
											name : 'unionLocal',
											maxWidth : 200,
											labelWidth : 80,
											width : '20%',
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
											width : '20%',
											listeners : {
												select : 'onContractUnionLocalScheduleSelect'
											}
										}, {
											xtype : 'combo',
											fieldLabel : 'Occ Code',
											bind : {
												store : '{setupContractUnionLocalScheduleOccCodeList}'
											},
											valueField : 'id',
											displayField : 'value',
											queryMode : 'local',
											emptyText : 'Select Occ Code...',
											name : 'occCode',
											maxWidth : 200,
											labelWidth : 70,
											width : '20%',
											listeners : {
												select : 'onContractUnionLocalScheduleOccCodeSelect'
											}
										}, {
											xtype : 'tbseparator'
										} ],

								columns : [ {
									xtype : 'rownumberer',
									width : 40
								}, {
									text : 'IdScale Rate',
									dataIndex : 'id',
									hidden : true,
									// flex : 1,
									minWidth : 150
								}, {
									text : 'IdSchedule Occupation',
									dataIndex : 'idScheduleOccupation',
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
									text : 'Prod',
									dataIndex : 'prod',
									// flex : 1,
									minWidth : 120
								}, {
									text : 'Effective Date',
									dataIndex : 'effectiveDate',
									//renderer:Ext.util.format.dateRenderer(Helper.getDefaultDateFormat()),
									flex : 1,
									minWidth : 200
								},

								{
									text : 'Scale Rate',
									dataIndex : 'scaleRate',
									// flex:1,
									minWidth : 100
								}, {
									text : 'Rate Units',
									dataIndex : 'rateUnits',
									// flex:1,
									minWidth : 100
								}, {
									text : 'Distant Scale Rate',
									dataIndex : 'distantScaleRate',
									// flex:1,
									minWidth : 150
								}, {
									text : 'Hourly Scale Rate',
									dataIndex : 'hourlyScaleRate',
									// flex:1,
									hidden : true,
									minWidth : 120
								}, {
									text : 'Hourly OT Scale Rate',
									dataIndex : 'hourlyOTScaleRate',
									minWidth : 150,
									// flex : 1,
									hidden : true
								}, {
									text : 'Contract Type',
									dataIndex : 'contractType',
									minWidth : 120,
									// flex : 1,
									hidden : true
								}, {
									text : 'Prod Fee',
									dataIndex : 'prodFee',
									minWidth : 100
								}, {
									text : 'Prod Fee Units',
									dataIndex : 'prodFeeUnits',
									minWidth : 120,
									hidden : true
								}, {
									text : 'Distant Hourly Scale Rate',
									dataIndex : 'distantHourlyScaleRate',
									hidden : true,
									minWidth : 150
								}, {
									text : 'Distant Hourly OT Rate',
									dataIndex : 'distantHourlyOtRate',
									hidden : true,
									minWidth : 150
								},

								{
									text : 'Distant Prod Fee',
									dataIndex : 'distantProdFee',
									hidden : true,
									minWidth : 100
								},
								{
									text : 'Benefit Hourly Scale Rate',
									dataIndex : 'benefitHourlyScaleRate',
									hidden : true,
									minWidth : 200
								},
								{
									text : 'UpdateUser',
									dataIndex : 'updateUser',
									hidden : true,
									minWidth : 100
								} ],
								region : 'center',
								bind : {
									store : '{setupContractUnionScheduleOccupationScaleList}'
								},
								flex : 1,
								split : true
							},
							{
								xtype : 'setup-contractunionscheduleoccupationscaleform',
								url : 'contractUnionScheduleOccScaleController/saveOrUpdateContractUnionScheduleOccupationScale',
								region : 'south',
								flex : 1,
								split : true,
								collapsible : true,
								hideCollapseTool : true,
								header : false,
								reference : 'contractUnionScheduleOccupationScaleForm'
							}

					]
				});