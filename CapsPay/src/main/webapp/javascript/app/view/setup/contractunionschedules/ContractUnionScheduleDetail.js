/**
 * contract-union-schedule detail view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.setup.contractunionschedules.ContractUnionScheduleDetail',
				{
					extend : 'Ext.container.Container',
					xtype : 'setup-contractunionscheduledetail',
					title : 'Contract-Union-Schedules',
					requires : [
							'Ext.container.Container',
							'CapsPay.view.setup.contractunionschedules.ContractUnionScheduleDetailModel',
							'CapsPay.view.setup.contractunionschedules.ContractUnionScheduleDetailController',
							'CapsPay.view.setup.contractunionschedules.ContractUnionScheduleForm' ],
					controller : 'setupcontractunionscheduleviewctrl',
					viewModel : {
						type : 'setupcontractunionscheduleviewmodel'
					},
					// added property to get the grid object and form xtype
					// dynamically
					gridObjXtype : 'customgrid',
					formObjXtype : 'contractunionscheduleform',
					// End
					layout : {
						type : 'border',
						align : 'stretch',
						pack : 'start'
					},
					items : [
							{
								xtype : 'customgrid',
								titleText : 'Contract-Union-Schedules',
								/*
								 * tbar : [ { xtype : 'combo', fieldLabel :
								 * 'Contract Name', valueField : 'id',
								 * displayField : 'contractName', emptyText :
								 * 'Select Contract...', reference :
								 * 'gridContractUnionBenefitCmb', queryMode :
								 * 'local', width : '50%', listConfig : {
								 * minWidth : 300 }, bind : { store :
								 * '{contractList}' }, listeners : { select :
								 * 'onContractSelect' }
								 *  }, { xtype : 'combo', fieldLabel : 'Union
								 * Local', bind:{
								 * store:'{setupContractUnionLocals}' },
								 * valueField:'id', displayField:'value',
								 * queryMode:'local', name : 'unionLocal', width :
								 * '25%' } ],
								 */

								dockedItems : [ {
									xtype : 'toolbar',
									dock : 'top',
									layout : 'anchor',

									items : [
											{
												xtype : 'combo',
												fieldLabel : 'Contract Name',
												valueField : 'id',
												displayField : 'contractName',
												emptyText : 'Select Contract...',
												reference : 'gridContractUnionScheduleCmb',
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
								} ],

								// gridSearchEnabled : false,
								columns : [ {
									xtype : 'rownumberer',
									width : 40
								}, {
									text : 'Schedule Code',
									dataIndex : 'scheduleCode',
									minWidth : 120,
									flex : 1
								}, {
									text : 'Schedule Code',
									dataIndex : 'scheduleName',
									minWidth : 200,
									flex : 1
								},
								{
									text : 'Description',
									dataIndex : 'description',
									minWidth : 350,
									flex : 1
								},
								{
									text : 'IdSchedule',
									dataIndex : 'idSchedule',
									hidden:true,
									minWidth : 100,
									flex : 1
								},
								{
									text : 'Update Count',
									dataIndex : 'updateCount',
									minWidth : 100,
									hidden:true,
									flex : 1
								},
								{
									text : 'Exempt Id',
									dataIndex : 'exemptId',
									minWidth : 100,
									hidden:true,
									flex : 1
								},
								{
									text : 'On Call Ind',
									dataIndex : 'onCallInd',
									minWidth : 100,
									hidden:true,
									flex : 1
								},
								{
									text : 'Min Call Hrs',
									dataIndex : 'minCallHrs',
									minWidth : 100,
									hidden:true,
									flex : 1
								},
								{
									text : 'Guarantee Days',
									dataIndex : 'guaranteeDays',
									minWidth : 100,
									hidden:true,
									flex : 1
								},
								{
									text : 'Guarantee Hrs',
									dataIndex : 'guaranteeHrs',
									minWidth : 100,
									hidden:true,
									flex : 1
								},
								{
									text : 'Timecard Type',
									dataIndex : 'timecardType',
									minWidth : 100,
									hidden:true,
									flex : 1
								},
								{
									text : 'Waive 2 of 150',
									dataIndex : 'waive2Of150',
									minWidth : 100,
									hidden:true,
									flex : 1
								},
								{
									text : 'OT Hourly Cap',
									dataIndex : 'otHourlyCap',
									minWidth : 100,
									hidden:true,
									flex : 1
								},
								
								{
									text : 'Prem Cap Day 6',
									dataIndex : 'premCapDay6',
									minWidth : 100,
									hidden:true,
									flex : 1
								},
								{
									text : 'Prem Cap Day 7',
									dataIndex : 'premCapDay7',
									minWidth : 100,
									hidden:true,
									flex : 1
								},
								{
									text : 'Weekly Cap',
									dataIndex : 'weeklyCap',
									minWidth : 100,
									hidden:true,
									flex : 1
								},
								{
									text : 'Max Basic Hourly Rate',
									dataIndex : 'maxBasicHourlyRate',
									minWidth : 200,
									hidden:true,
									flex : 1
								},
								{
									text : 'Sum To Total',
									dataIndex : 'sumToTotal',
									minWidth : 100,
									hidden:true,
									flex : 1
								},
								
								{
									text : 'Gold Time Paid Gap Interval',
									dataIndex : 'goldTimePaidGapInterval',
									minWidth : 200,
									hidden:true,
									flex : 1
								},
								{
									text : 'Gold Time Paid Gap Interval',
									dataIndex : 'goldTimeUnPaidGapInterval',
									minWidth : 200,
									hidden:true,
									flex : 1
								},
								{
									text : 'Pay Same As Non-Exempt',
									dataIndex : 'paySameAsNonExempt',
									minWidth : 100,
									hidden:true,
									flex : 1
								},
								{
									text : 'Pay Gold OT Only',
									dataIndex : 'payGoldOTOnly',
									minWidth : 100,
									hidden:true,
									flex : 1
								},
								{
									text : 'Pay MP',
									dataIndex : 'payMP',
									minWidth : 100,
									hidden:true,
									flex : 1
								},
								{
									text : 'Pay NP',
									dataIndex : 'payNP',
									minWidth : 100,
									hidden:true,
									flex : 1
								},
								{
									text : 'Pay RV',
									dataIndex : 'payRV',
									minWidth : 100,
									hidden:true,
									flex : 1
								},
								{
									text : 'Max Mult When OT Cap Reached',
									dataIndex : 'maxMultWhenOTCapReached',
									minWidth : 250,
									hidden:true,
									flex : 1
								},
								{
									text : 'Weekly OT',
									dataIndex : 'weeklyOT',
									minWidth : 100,
									hidden:true,
									flex : 1
								},
								{
									text : 'Scale OT',
									dataIndex : 'scaleOT',
									minWidth : 100,
									hidden:true,
									flex : 1
								},
								{
									text : 'Pay LD',
									dataIndex : 'payLD',
									minWidth : 100,
									hidden:true,
									flex : 1
								},
								{
									text : 'Dist Gty Days',
									dataIndex : 'distGtyDays',
									minWidth : 100,
									hidden:true,
									flex : 1
								},
								{
									text : 'Dist Gty Hrs',
									dataIndex : 'distGtyHrs',
									minWidth : 250,
									hidden:true,
									flex : 1
								},
								{
									text : 'Pay PF',
									dataIndex : 'payPF',
									minWidth : 100,
									hidden:true,
									flex : 1
								},
								{
									text : 'Pay Shrt Wk Studio',
									dataIndex : 'payShrtWkStudio',
									minWidth : 100,
									hidden:true,
									flex : 1
								},
								{
									text : 'Hide Guarantee Hrs',
									dataIndex : 'hideGuaranteeHrs',
									minWidth : 150,
									hidden:true,
									flex : 1
								},
								{
									text : 'Pay At Scale Rate',
									dataIndex : 'payAtScaleRate',
									minWidth : 150,
									hidden:true,
									flex : 1
								},
								{
									text : 'Venue High Time',
									dataIndex : 'venueHighTime',
									minWidth : 100,
									hidden:true,
									flex : 1
								},
								{
									text : 'Venue Rigging Time',
									dataIndex : 'venueRiggingTime',
									minWidth : 200,
									hidden:true,
									flex : 1
								},
								{
									text : 'Venue Const Time',
									dataIndex : 'venueConstTime',
									minWidth : 150,
									hidden:true,
									flex : 1
								},
								{
									text : 'Venue Loading Time',
									dataIndex : 'venueLoadingTime',
									minWidth : 150,
									hidden:true,
									flex : 1
								},
								{
									text : 'Venue Maint Costcode Time',
									dataIndex : 'venueMaintCostcodeTime',
									minWidth : 200,
									hidden:true,
									flex : 1
								},
								{
									text : 'Venue Maint Costcode Value',
									dataIndex : 'venueMaintCostcodeValue',
									minWidth : 200,
									hidden:true,
									flex : 1
								},
								{
									text : 'Venue JobTitle Day Split',
									dataIndex : 'venueJobTitleDaySplit',
									minWidth : 200,
									hidden:true,
									flex : 1
								},
								{
									text : 'Pay 2nd Meal',
									dataIndex : 'pay2ndMeal',
									minWidth : 150,
									hidden:true,
									flex : 1
								},
								{
									text : 'Pay Wkly Unworked Hrs At 1X',
									dataIndex : 'payWklyUnworkedHrsAt1X',
									minWidth : 200,
									hidden:true,
									flex : 1
								},
								{
									text : 'Auto Apply Wrap Grace',
									dataIndex : 'autoApplyWrapGrace',
									minWidth : 200,
									hidden:true,
									flex : 1
								},
								{
									text : 'Suppress Daily Guar For Wkly',
									dataIndex : 'suppressDailyGuarForWkly',
									minWidth : 200,
									hidden:true,
									flex : 1
								},
								{
									text : 'Display MP Msg',
									dataIndex : 'displayMPMsg',
									minWidth : 200,
									hidden:true,
									flex : 1
								},
								{
									text : 'Suppress MP Waived Msg',
									dataIndex : 'suppressMPWaivedMsg',
									minWidth : 200,
									hidden:true,
									flex : 1
								},
								{
									text : 'Stay On Day7 Until Break',
									dataIndex : 'stayOnDay7UntilBreak',
									minWidth : 200,
									hidden:true,
									flex : 1
								},
								{
									text : 'Set 200 After 8hrs 150',
									dataIndex : 'set200After8hrs150',
									minWidth : 200,
									hidden:true,
									flex : 1
								},
								{
									text : 'One Idle Day Breaks Wk',
									dataIndex : 'oneIdleDayBreaksWk',
									minWidth : 200,
									hidden:true,
									flex : 1
								},
								{
									text : 'Disallow Pay Hourly',
									dataIndex : 'disallowPayHourly',
									minWidth : 200,
									hidden:true,
									flex : 1
								},
								{
									text : 'Disallow Pay Daily',
									dataIndex : 'disallowPayDaily',
									minWidth : 200,
									hidden:true,
									flex : 1
								},
								{
									text : 'Disallow Pay Weekly',
									dataIndex : 'disallowPayWeekly',
									minWidth : 200,
									hidden:true,
									flex : 1
								},
								{
									text : 'Disallow Hourly Gty',
									dataIndex : 'disallowHourlyGty',
									minWidth : 200,
									hidden:true,
									flex : 1
								},
								{
									text : 'Hide Drive Time',
									dataIndex : 'hideDriveTime',
									minWidth : 200,
									hidden:true,
									flex : 1
								}
								],
								region : 'center',
								bind : {
									store : '{setupContractUnionSchedules}'
								},
								flex : 1,
								split : true,
								listeners : {
									itemclick : 'onContractUnionScheduleSelect'
								}
							},
							{
								xtype : 'contractunionscheduleform',
								url : 'contractUnionScheduleController/saveOrUpdateContractUnionSchedule',// CapsPay.util.Helper.getServicePath()+'Employees.json',
								region : 'south',
								flex : 1,
								split : true,
								collapsible : true,
								hideCollapseTool : true,
								header : false,
								reference : 'contractunionscheduleform'
							}

					]
				});