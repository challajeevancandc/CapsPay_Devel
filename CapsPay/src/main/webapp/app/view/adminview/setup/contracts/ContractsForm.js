/**
 * setup-contracts form
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.contracts.ContractsForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : ['CapsPay.view.common.CustomForm'],
	xtype : 'setup-contractsform',
	bodyPadding : '5 0 5 10',
	autoScroll : true,
	fieldDefaults : {
		labelWidth : 180,
		labelSeparator : ''
	},
	items : [
	/* hidden field is used to save/update/delete the form */
	{
		xtype : 'hiddenfield',
		fieldLabel : 'ContractId',
		reference : 'txtContractId',
		name : 'contractId'
	}, {
		xtype : 'hiddenfield',
		fieldLabel : 'UpdateCount',
		name : 'updateCount'
	},
	/* end hidden field */
	{
		xtype : 'container',
		layout : 'hbox',
		items : [{
			xtype : 'container',
			layout : 'vbox',
			defaults : {
				xtype : 'customtextfield',
				width : 700
			},
			items : [{
				xtype : 'customtextfield',
				fieldLabel : 'Contract Name',
				maxLength : 128,
				allowBlank : false,
				vtype : 'spaceNotAllowed',
				name : 'contractName',
				reference : 'contractName'
			}, {
				xtype : 'customtextarea',
				fieldLabel : 'Description',
				allowBlank : false,
				name : 'description',
				vtype : 'alphaNemericWithSpecialChar',
				reference : 'description'
			}, {
				xtype : 'panel',
				layout : 'column',
				defaults : {
					xtype : 'checkbox',
					inputValue : 1,
					uncheckedValue : 0
				},
				border : false,
				items : [{
					columnWidth : .5,
					xtype : 'container',
					layout : {
						type : 'vbox',
						align : 'stretch',
						pack : 'start'
					},
					defaults : {
						labelWidth : 180,
						xtype : 'checkbox',
						width : 400,
						inputValue : 1,
						uncheckedValue : 0
					},
					items : [{
						fieldLabel : 'Active',
						name : 'isActive',
						reference : 'activeField'
					}, {
						xtype : 'combo',
						selectOnFocus : true,
						bind : {
							store : '{contractTypeComboList}'
						},
						valueField : 'lookupId',
						displayField : 'value',
						listConfig : {
							minWidth : 300
						},
						queryMode : 'local',
						fieldLabel : 'Contract Type',
						forceSelection : true,
						allowBlank : false,
						name : 'contractTypeId',
						reference : 'contractTypeCmb'
					}, {
						xtype : 'combo',
						selectOnFocus : true,
						bind : {
							store : '{timeRoundingDayMinsComboList}'
						},
						listConfig : {
							minWidth : 300
						},
						queryMode : 'local',
						valueField : 'value',
						displayField : 'description',
						fieldLabel : 'Time Rounding Day Mins',
						forceSelection : true,
						allowBlank : false,
						name : 'timeRoundingDayMins'
					}, {
						xtype : 'combo',
						selectOnFocus : true,
						bind : {
							store : '{timeRoundingDayMinsComboList}'
						},
						listConfig : {
							minWidth : 300
						},
						queryMode : 'local',
						valueField : 'value',
						displayField : 'description',
						fieldLabel : 'Time Rounding Punch Mins',
						forceSelection : true,
						allowBlank : false,
						name : 'timeRoundingPunchMins'
					}, {
						xtype : 'customnumberfield',
						fieldLabel : 'Travel Hours Min',
						maxLength : 9,
						decimalPrecision : 2,
						name : 'travelHoursMin'
					}, {
						fieldLabel : 'Consec Days from Pev Week',
						name : 'isPrevWeekConsecDays'
					}, {
						fieldLabel : 'Sunday is Day 7',
						name : 'isSundayIsDay7'
					}, {
						fieldLabel : 'Calc Fringes',
						checked : true,
						name : 'isCalcFringes'
					}, {
						fieldLabel : 'Does Not Require Hire Loc',
						name : 'isDoesNotRequireHireLocations'
					}, {
						xtype : 'customtextfield',
						fieldLabel : 'AM Contract Type',
						maxLength : 20,
						name : 'amContractType'
					}, {
						fieldLabel : 'Sick Time Accrual',
						checked : true,
						name : 'isSickTimeAccrual'
					},{
						fieldLabel : 'SOH Applies',
						name : 'isSOHApplies'
					}, {
						xtype : 'datefield',
						fieldLabel : 'Contract Expiration',
						maxWidth : 300,
						format : Helper.getDefaultDateFormat(),
						name : 'contractExpirationDate',
						reference : 'contractExpirationDate'
					}, {
						fieldLabel : 'At Scale Warning',
						name : 'isScaleWarning'
					}]
				}, {
					columnWidth : 0.5,
					xtype : 'container',
					layout : {
						type : 'vbox',
						align : 'stretch',
						pack : 'start'
					},
					margin : '0 0 0 10',
					defaults : {
						labelWidth : 230,
						xtype : 'checkbox',
						width : 400,
						inputValue : 1,
						uncheckedValue : 0
					},
					items : [{
						fieldLabel : 'Apply Producers Week',
						name : 'isApplyProducersWeek'
					},{
						fieldLabel : 'Gold Time Supported',
						name : 'goldTimeSupported'
					}, {
						fieldLabel : 'Half Day Allowed',
						checked : true,
						name : 'isHalfDayAllowed'
					}, {
						xtype : 'combo',
						selectOnFocus : true,
						bind : {
							store : '{otRoundingMinsComboList}'
						},
						listConfig : {
							minWidth : 300
						},
						queryMode : 'local',
						valueField : 'value',
						displayField : 'description',
						fieldLabel : 'OT Rounding Mins',
						forceSelection : true,
						allowBlank : false,
						name : 'otRoundingMins'
					}, {
						xtype : 'customnumberfield',
						fieldLabel : 'Travel Hours Max',
						maxLength : 9,
						decimalPrecision : 2,
						name : 'travelHoursMax'
					}, {
						fieldLabel : 'Same OT Bump rate on premium days',
						name : 'isSameBumpOnPremiumDays'
					}, {
						fieldLabel : 'NDB Allowed',
						name : 'isNdbAllowed'
					}, {
						fieldLabel : 'Force Prem OT Based on 10',
						name : 'isForcePremOtBased10'
					}, {
						fieldLabel : 'Hide Drive Time on Timecard',
						name : 'isHideDriveTime'
					}, {
						fieldLabel : 'Is Non Union',
						name : 'isNonUnion'
					}, {
						fieldLabel : 'Display Employer Contributions',
						name : 'isDisplayEmployerContributions'
					}, {
						fieldLabel : 'Hide Unpaid Travel on Timecard',
						name : 'isHideUnpaidTravel'
					}, {
						xtype : 'combo',
						selectOnFocus : true,
						bind : {
							store : '{dgaAgreemntCodesComboList}'
						},
						listConfig : {
							minWidth : 300
						},
						queryMode : 'local',
						valueField : 'dgaAgreeCode',
						displayField : 'dgaAgreeName',
						fieldLabel : 'DGA Agreement Code',	
						forceSelection : true,
						name : 'dgaAgreemntCode'
					},{
						fieldLabel : 'Home Plan',
						name : 'isHomePlan'
					},{
						fieldLabel : 'Hide Sick Leave on Check Stub',
						name : 'isHideSickLeaveOnCheckStub'
					}]
				}]
			}]
		}, {
			xtype : 'container',
			layout : {
				type : 'vbox',
				align : 'stretch',
				pack : 'start'
			},
			defaults : {
				labelWidth : 100,
				width : 400,
				maxLength : 250
			},
			items : [{
				xtype : 'customtextarea',
				fieldLabel : 'Scale Notes',
				name : 'scaleNotes',
				vtype : 'alphaNemericWithSpecialChar',
				margin : '0 0 0 10',
				reference : 'scaleNotes'
			}, {
				xtype : 'customtextarea',
				fieldLabel : 'Rule Notes',
				name : 'ruleNotes',
				vtype : 'alphaNemericWithSpecialChar',
				margin : '30 0 0 10',
				reference : 'ruleNotes'
			}, {
				xtype : 'customtextarea',
				fieldLabel : 'Fringe Notes',
				name : 'fringeNotes',
				vtype : 'alphaNemericWithSpecialChar',
				margin : '10 0 0 10',
				reference : 'fringeNotes'
			}]
		}]
	}, {
		xtype : 'container',
		layout : 'hbox',
		padding : '5 5 0 0',
		items : [{
			xtype : 'displayfield',
			fieldLabel : 'Last updated By'
		}, {
			xtype : 'displayfield',
			name : 'userId'
		}, {
			xtype : 'displayfield',
			labelSeparator : '',
			margin : '0 0 0 10',
			labelWidth : 15,
			fieldLabel : ' @ '
		}, {
			xtype : 'displayfield',
			margin : '0 0 0 10',
			name : 'updateDatetime'
		}]
	}]
});