/**
 * contract-union-schedule detail view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.contractunionschedules.ContractUnionSchedule',
{
	extend : 'Ext.form.Panel',
	xtype : 'setup-contractunionschedule',
	title : 'Contract-Union-Schedules',
	requires : [
			'Ext.container.Container',
			'CapsPay.view.adminview.setup.contractunionschedules.ContractUnionScheduleModel',
			'CapsPay.view.adminview.setup.contractunionschedules.ContractUnionScheduleController',
			'CapsPay.view.adminview.setup.contractunionschedules.ContractUnionScheduleForm' ],
	controller : 'setup-contractunionschedule-viewctrl',
	viewModel : {
		type : 'setup-contractunionschedule-viewmodel'
	},
	// added property to get the grid object and form xtype
	// dynamically
	gridReference : 'contractUnionScheduleGrid',
	formReference : 'contractUnionScheduleForm',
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
				modelName : 'CapsPay.model.setup.ContractUnionSchedule',
				reference : 'contractUnionScheduleGrid',
				//titleText : 'Contract-Union-Schedules',

				tbar : [ {
					xtype : 'combo',
					selectOnFocus : true,
					forceSelection : true,
					fieldLabel : 'Contract Name',
					cls : 'tbLblCls',
					labelSeparator : '',
					valueField : 'contractId',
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
					forceSelection : true,
					fieldLabel : 'Union Local',
					cls : 'tbLblCls',
					labelSeparator : '',
					margin : '0 0 0 10',
					bind : {
						store : '{setupContractUnionLocals}'
					},
					valueField : 'contractUnionId',
					displayField : 'unionId',
					queryMode : 'local',
					reference : 'unionLocalCombo',
					padding : '5 5 0 0',
					name : 'contractUnionId',
					labelWidth : 80,
					maxWidth : 200,
					width : '25%',
					listeners : {
						select : 'onUnionLocalSelect'
					}
				} ],

				columns : [ {
					xtype : 'rownumberer',
					width : 40
				}, {
					text : 'Schedule Code',
					dataIndex : 'scheduleCode',
					minWidth : 120,
					flex : 1,
					filterField : true 
				}, {
					text : 'Schedule Name',
					dataIndex : 'scheduleName',
					minWidth : 200,
					flex : 1,
					filterField : true 
				}, {
					text : 'Description',
					dataIndex : 'description',
					minWidth : 350,
					flex : 1,
					filterField : true 
				}, {
					text : 'Contract Union Id',
					dataIndex : 'contractUnionId',
					hidden : true,
					minWidth : 100,
					flex : 1
				}, {
					text : 'ScheduleId',
					dataIndex : 'contractUnionScheduleId',
					hidden : true,
					minWidth : 100,
					flex : 1
				}, {
					text : 'Update Count',
					dataIndex : 'updateCount',
					minWidth : 100,
					hidden : true,
					flex : 1
				}, {
					text : 'Exempt Id',
					dataIndex : 'isExemptInd',
					minWidth : 100,
					hidden : true,
					flex : 1
				}, {
					text : 'On Call Ind',
					dataIndex : 'isOnCallInd',
					minWidth : 100,
					hidden : true,
					flex : 1
				}, {
					text : 'Min Call Hrs',
					dataIndex : 'minimumCallHours',
					minWidth : 100,
					hidden : true,
					renderer:  Ext.util.Format.numberRenderer('0.00'),
					flex : 1
				}, {
					text : 'Guarantee Days',
					dataIndex : 'guaranteeDays',
					minWidth : 100,
					hidden : true,
					flex : 1
				}, {
					text : 'Guarantee Hrs',
					dataIndex : 'guaranteeHours',
					minWidth : 100,
					hidden : true,
					renderer:  Ext.util.Format.numberRenderer('0.00'),
					flex : 1
				}, {
					text : 'Timecard Type',
					dataIndex : 'timeCardType',
					minWidth : 100,
					hidden : true,
					flex : 1
				}, {
					text : 'Waive 2 of 150',
					dataIndex : 'isWaive2Of150',
					minWidth : 100,
					hidden : true,
					flex : 1
				}, {
					text : 'OT Hourly Cap',
					dataIndex : 'hourlyOTRateCap',
					minWidth : 100,
					hidden : true,
					renderer:  Ext.util.Format.numberRenderer('0.000000'),
					flex : 1
				},

				{
					text : 'Prem Cap Day 6',
					dataIndex : 'premiumCapForDay6',
					minWidth : 100,
					hidden : true,
					renderer:  Ext.util.Format.numberRenderer('0.00'),
					flex : 1
				}, {
					text : 'Prem Cap Day 7',
					dataIndex : 'premiumCapForDay7',
					minWidth : 100,
					hidden : true,
					renderer:  Ext.util.Format.numberRenderer('0.00'),
					flex : 1
				}, {
					text : 'Weekly Cap',
					dataIndex : 'weeklyCap',
					minWidth : 100,
					hidden : true,
					renderer:  Ext.util.Format.numberRenderer('0.000000'),
					flex : 1
				}, {
					text : 'Max Basic Hourly Rate',
					dataIndex : 'maximumBasicHourlyRate',
					minWidth : 200,
					hidden : true,
					renderer:  Ext.util.Format.numberRenderer('0.000000'),
					flex : 1
				}, {
					text : 'Sum To Total',
					dataIndex : 'sumToTotal',
					minWidth : 100,
					hidden : true,
					flex : 1
				},

				{
					text : 'Gold Time Paid Gap Interval',
					dataIndex : 'goldTimePaidGap',
					minWidth : 200,
					hidden : true,
					renderer:  Ext.util.Format.numberRenderer('0.00'),
					flex : 1
				}, {
					text : 'Gold Time Unpaid Gap Interval',
					dataIndex : 'goldTimeUnPaidGap',
					minWidth : 200,
					hidden : true,
					renderer:  Ext.util.Format.numberRenderer('0.00'),
					flex : 1
				}, {
					text : 'Pay Same As Non-Exempt',
					dataIndex : 'isOnCallPaySameAsNonExempt',
					minWidth : 100,
					hidden : true,
					flex : 1
				}, {
					text : 'Pay Gold OT Only',
					dataIndex : 'isPayGoldOTOnly',
					minWidth : 100,
					hidden : true,
					flex : 1
				}, {
					text : 'Pay MP',
					dataIndex : 'isOnCallPayMealPenalty',
					minWidth : 100,
					hidden : true,
					flex : 1
				}, {
					text : 'Pay NP',
					dataIndex : 'isOnCallPayNP',
					minWidth : 100,
					hidden : true,
					flex : 1
				}, {
					text : 'Pay RV',
					dataIndex : 'isOnCallPayRV',
					minWidth : 100,
					hidden : true,
					flex : 1
				}, {
					text : 'Max Mult When OT Cap Reached',
					dataIndex : 'maximumMultiplierWhenOTCapReached',
					minWidth : 250,
					hidden : true,
					renderer:  Ext.util.Format.numberRenderer('0.00'),
					flex : 1
				}, {
					text : 'Weekly OT',
					dataIndex : 'isWeeklyOT',
					minWidth : 100,
					hidden : true,
					flex : 1
				}, {
					text : 'Scale OT',
					dataIndex : 'isUseScaleOTRate',
					minWidth : 100,
					hidden : true,
					flex : 1
				}, {
					text : 'Pay LD',
					dataIndex : 'isOnCallPayLD',
					minWidth : 100,
					hidden : true,
					flex : 1
				}, {
					text : 'Dist Gty Days',
					dataIndex : 'distantGuaranteeDays',
					minWidth : 100,
					hidden : true,
					flex : 1
				}, {
					text : 'Dist Gty Hrs',
					dataIndex : 'distantGuaranteeHours',
					minWidth : 250,
					hidden : true,
					renderer:  Ext.util.Format.numberRenderer('0.00'),
					flex : 1
				}, {
					text : 'Pay PF',
					dataIndex : 'isPayProdFee',
					minWidth : 100,
					hidden : true,
					flex : 1
				}, {
					text : 'Pay Shrt Wk Studio',
					dataIndex : 'isPayShortWeekStudio',
					minWidth : 100,
					hidden : true,
					flex : 1
				}, {
					text : 'Hide Guarantee Hrs',
					dataIndex : 'isHideGuaranteeHours',
					minWidth : 150,
					hidden : true,
					flex : 1
				}, {
					text : 'Pay At Scale Rate',
					dataIndex : 'isPayAtScaleRate',
					minWidth : 150,
					hidden : true,
					flex : 1
				}, {
					text : 'Venue High Time',
					dataIndex : 'isVenueHighTime',
					minWidth : 100,
					hidden : true,
					flex : 1
				}, {
					text : 'Venue Rigging Time',
					dataIndex : 'isVenueRiggingTime',
					minWidth : 200,
					hidden : true,
					flex : 1
				}, {
					text : 'Venue Const Time',
					dataIndex : 'isVenueConstTime',
					minWidth : 150,
					hidden : true,
					flex : 1
				}, {
					text : 'Venue Loading Time',
					dataIndex : 'isVenueLoadingTime',
					minWidth : 150,
					hidden : true,
					flex : 1
				}, {
					text : 'Venue Maint Costcode Time',
					dataIndex : 'isVenueMaintCostCodeTime',
					minWidth : 200,
					hidden : true,
					flex : 1
				}, {
					text : 'Venue Maint Costcode Value',
					dataIndex : 'venueMaintCostCodeValue',
					minWidth : 200,
					hidden : true,
					flex : 1
				}, {
					text : 'Venue JobTitle Day Split',
					dataIndex : 'isVenueJobTitleDaySplit',
					minWidth : 200,
					hidden : true,
					flex : 1
				}, {
					text : 'Pay 2nd Meal',
					dataIndex : 'isPaySecondMeal',
					minWidth : 150,
					hidden : true,
					flex : 1
				}, {
					text : 'Pay Wkly Unworked Hrs At 1X',
					dataIndex : 'isPayWeeklyUnWorkedHoursAt1x',
					minWidth : 200,
					hidden : true,
					flex : 1
				}, {
					text : 'Auto Apply Wrap Grace',
					dataIndex : 'isAutoApplyWrapGrace',
					minWidth : 200,
					hidden : true,
					flex : 1
				}, {
					text : 'Suppress Daily Guar For Wkly',
					dataIndex : 'isSupressDailyGuaranteeForWeekly',
					minWidth : 200,
					hidden : true,
					flex : 1
				}, {
					text : 'Display MP Msg',
					dataIndex : 'isDisplayMPMessage',
					minWidth : 200,
					hidden : true,
					flex : 1
				}, {
					text : 'Suppress MP Waived Msg',
					dataIndex : 'isSuppressMPWaivedMessage',
					minWidth : 200,
					hidden : true,
					flex : 1
				}, {
					text : 'Stay On Day7 Until Break',
					dataIndex : 'isStayOnDay7UntilBreak',
					minWidth : 200,
					hidden : true,
					flex : 1
				}, {
					text : 'Set 200 After 8hrs 150',
					dataIndex : 'isSet200After8Hours150x',
					minWidth : 200,
					hidden : true,
					flex : 1
				}, {
					text : 'One Idle Day Breaks Wk',
					dataIndex : 'isOneIdleDayBreaksWeek',
					minWidth : 200,
					hidden : true,
					flex : 1
				}, {
					text : 'Disallow Pay Hourly',
					dataIndex : 'isDisallowPayHourlyOnTimeCard',
					minWidth : 200,
					hidden : true,
					flex : 1
				}, {
					text : 'Disallow Pay Daily',
					dataIndex : 'isDisallowPayDailyOnTimeCard',
					minWidth : 200,
					hidden : true,
					flex : 1
				}, {
					text : 'Disallow Pay Weekly',
					dataIndex : 'isDisallowPayWeeklyOnTimeCard',
					minWidth : 200,
					hidden : true,
					flex : 1
				}, {
					text : 'Disallow Hourly Gty',
					dataIndex : 'isDisallowPayHourlyGuaranteesOnTimeCard',
					minWidth : 200,
					hidden : true,
					flex : 1
				}, {
					text : 'Hide Drive Time',
					dataIndex : 'isHideDriveTime',
					minWidth : 200,
					hidden : true,
					flex : 1
				},
				{
					text : 'Show Daily Rate',
					dataIndex : 'isShowDailyRate',
					minWidth : 100,
					flex : 1
				}
				],
				region : 'center',
				bind : {
					store : '{setupContractUnionSchedules}'
				},
				flex : 1,
				split : true
			},
			{
				xtype : 'setup-contractunionscheduleform',
				url : 'contractUnionScheduleController/saveOrUpdateContractUnionSchedule',
				region : 'south',
				flex : 4,
				maxHeight : 540,
				split : true,
				collapsible : true,
				hideCollapseTool : true,
				header : false,
				permissionType : 'HgSchedule',
				reference : 'contractUnionScheduleForm'
			}

	]
});