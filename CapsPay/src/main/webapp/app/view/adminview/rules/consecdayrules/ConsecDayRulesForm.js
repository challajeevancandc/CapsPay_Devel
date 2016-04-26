/**
 * ConsecDayRules form view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.rules.consecdayrules.ConsecDayRulesForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : [ 'CapsPay.view.common.CustomForm' ],
	xtype : 'rules-consecdayrulesform',
	bodyPadding : '5 0 5 10',
	autoScroll : true,
	isDuplicateBtn : true,
	layout : {
		type : 'vbox',
		align : 'stretch',
		pack : 'start'
	},
	fieldDefaults : {
		labelWidth : 170,
		labelSeparator : '',
		anchor : '100%'
	},
	items : [

	{
		xtype : 'form',
		border : false,
		reference : 'consecDayRuleForm',
		items : [ {
			xtype : 'fieldset',
			border : '0 0 1 0',
			items : [ 
			 //hidden field used to save the form data
			 {
				 xtype : 'hiddenfield',
				 name : 'consecutiveDayRuleId'
			 },
			 {
				 xtype : 'hiddenfield',
				 name : 'updateCount'
			 }, 
			 // end of hidden field
			 {
				xtype : 'customtextfield',
				fieldLabel : 'Rule Name',
				maxWidth : 640,
				allowBlank : false,
				maxLength : 45,
				reference : 'ruleNameField',
				name : 'consecutiveDayRuleName'
			}, {
				xtype : 'customtextarea',
				fieldLabel : 'Description',
				maxWidth : 640,
				allowBlank : false,
				maxLength : 255,
				name : 'description'
			}, {
				xtype : 'fieldcontainer',
				layout : 'hbox',
				items : [ {
					xtype : 'checkbox',
					fieldLabel : 'Is Active',
					width : '50%',
					maxWidth : 200,
					inputValue : 1,
					uncheckedValue : 0,
					name : 'isActive'
				}, {
					xtype : 'numberfield',
					fieldLabel : 'Must work day(s) before',
					labelWidth : 140,
					allowDecimals : false,
					hideTrigger : true,
					maxLength : 1,
					maxValue : 2,
					margin : '0 0 0 10',
					width : '30%',
					maxWidth : 200,
					name : 'mustWorkBefore',
					value : '0'
				}, {
					xtype : 'numberfield',
					fieldLabel : 'Must work day(s) after',
					labelWidth : 140,
					margin : '0 0 0 10',
					width : '30%',
					maxWidth : 220,
					allowDecimals : false,
					hideTrigger : true,
					maxLength : 1,
					maxValue : 2,
					name : 'mustWorkAfter',
					value : '0'
				}, {
					xtype : 'checkbox',
					fieldLabel : 'Idle also Ok Before/After',
					labelWidth : 150,
					width : '20%',
					maxWidth : 200,
					margin : '0 0 0 10',
					inputValue : 1,
					uncheckedValue : 0,
					name : 'idleBeforeAfterOk'
				} ]
			}, {
				xtype : 'fieldcontainer',
				layout : 'hbox',
				items : [ {
					xtype : 'checkbox',
					fieldLabel : 'Any 2 Idle Days Break Wk',
					width : '50%',
					maxWidth : 200,
					inputValue : 1,
					uncheckedValue : 0,
					name : 'any2IdleDaysBreakWk'
				}, {
					xtype : 'checkbox',
					fieldLabel : 'Must be day 1-5',
					labelWidth : 140,
					margin : '0 0 0 10',
					width : '50%',
					maxWidth : 200,
					inputValue : 1,
					uncheckedValue : 0,
					name : 'mustBeDay15'
				}, {
					xtype : 'numberfield',
					fieldLabel : 'Rounding mins',
					labelWidth : 140,
					margin : '0 0 0 10',
					width : '30%',
					maxWidth : 220,
					allowDecimals : true,
					hideTrigger : true,
					maxLength : 4,
					name : 'roundingMins',
					decimalPrecision : 2,
					value : 0
				}, {
					xtype : 'checkbox',
					fieldLabel : 'Is Work',
					labelWidth : 150,
					width : '20%',
					maxWidth : 200,
					margin : '0 0 0 10',
					inputValue : 1,
					uncheckedValue : 0,
					reference : 'cbIsWork',
					name : 'isWork',
					listeners : {
						change : 'isWorkChecked'
					}
				} ]
			} ]

		} ]
	}, {
		xtype : 'form',
		border : false,
		reference : 'consecDayRuleDetailform',
		items : [ {
			xtype : 'fieldset',
			margin : '0 0 0 0',
			border : '0 0 0 0',
			items : [ {
				xtype : 'fieldcontainer',
				layout : 'hbox',
				defaults : {
					padding : '0 0 0 0'
				},
				items : [ {
		    		xtype : 'datefield',
					fieldLabel : 'Effective Date',
					width : '40%',
					maxWidth : 300,
					allowBlank : false,
					format : Helper.getDefaultDateFormat(),
					reference : 'effectiveDate',
					name : 'effectiveDate'
		    	}, {
					xtype : 'combo',
					selectOnFocus : true,
					fieldLabel : 'Effective-Dated Rows',
					valueField : 'effectiveDate',
					displayField : 'effectiveDate',
					labelWidth : 140,
					margin : '0 0 0 10',
					width : '40%',
					maxWidth : 250,
					queryMode : 'local',
					bind : {
						store  : '{consecDayRuleEfectiveDateComboList}'
					},
					submitValue : false,
					reference : 'effectiveDateList',
					name : 'effectiveDate',
					listeners : {
						select : 'onEffectiveDateSelect'
					}
				} ]
			},
			/* first row */
			{
				xtype : 'container',
				defaults : {
					padding : '5 0 0 10'
				},
				layout : {
					type : 'column',
					pack : 'start'
				},
				items : [ {
					//columnWidth : .15,
					width : 160,
					maxWidth : 160,
					padding : '5 0 0 0',
					xtype : 'displayfield',
					labelWidth : 160,
					submitValue : false,
					fieldLabel : 'Day Type'
				},
				{
					columnWidth : .07,
					xtype : 'label',
					text : 'Counts To Consec'
				}, {
					columnWidth : .07,
					xtype : 'label',
					text : 'Counts To Work week'
				}, {
					columnWidth : .07,
					xtype : 'label',
					text : 'Counts To 2 Consec Idle'
				}, {
					columnWidth : .07,
					xtype : 'label',
					text : 'Include in Wkly OT'
				}, {
					columnWidth : .07,
					xtype : 'label',
					text : 'Include Day in Wkly Guar'
				}, {
					columnWidth : .07,
					xtype : 'label',
					text : 'Pay Band'
				}, {
					columnWidth : .07,
					xtype : 'label',
					text : 'Pay Code'
				}, {
					columnWidth : .07,
					xtype : 'label',
					text : 'Pay Rate Src'
				}, {
					columnWidth : .07,
					xtype : 'label',
					text : 'Pay Hours'
				}, {
					columnWidth : .07,
					xtype : 'label',
					text : 'OT Premium'
				}, {
					columnWidth : .07,
					xtype : 'label',
					text : 'Pension Code'
				}, {
					columnWidth : .07,
					xtype : 'label',
					text : 'Pension Hours'
				}

				]
			},
			/* end of first row */

			/* second row */
			{
				xtype : 'form',
				border : false,
				reference : 'dayType1Form',
				defaults : {
					padding : '5 0 0 10'
				},
				layout : {
					type : 'column',
					pack : 'start'
				},
				items : [ {
					xtype:'hiddenfield',
					name : 'dayType',
					value : '1'
				},
				{
					xtype:'hiddenfield',
					name : 'consecutiveDayRuleId'
				},
				{
					xtype:'hiddenfield',
					name : 'consecutiveDayRuleDetailId'
				},
				{
					//columnWidth : .15,
					width : 160,
					maxWidth : 160,
					padding : '5 0 0 0',
					xtype : 'displayfield',
					submitValue : false,
					fieldLabel : '1st day of 1st wk',
					labelWidth : 160,
					bind : {
						hidden : '{cbIsWork.checked}'
					}
				}, {
					//columnWidth : .15,
					width : 160,
					maxWidth : 160,
					padding : '5 0 0 0',
					xtype : 'displayfield',
					submitValue : false,
					fieldLabel : 'Work',
					labelWidth : 160,
					bind : {
						hidden : '{!cbIsWork.checked}'
					},
					labelStyle :  'visibility : hidden'
				}, {
					columnWidth : .07,
					xtype : 'checkbox',
					inputValue : 1,
					uncheckedValue : 0,
					reference : 'cbCountsToConsec1',
					bind : {
						disabled : '{cbIsWork.checked}'
					},
					name : 'countsToConsec'
				}, {
					columnWidth : .07,
					xtype : 'checkbox',
					inputValue : 1,
					uncheckedValue : 0,
					reference : 'cbCountsToWorkweek1',
					bind : {
						disabled : '{cbIsWork.checked}'
					},
					name : 'countsToWorkweek'
				}, {
					columnWidth : .07,
					xtype : 'checkbox',
					inputValue : 1,
					uncheckedValue : 0,
					reference : 'cbCountsTo2ConsecIdle1',
					bind : {
						disabled : '{cbIsWork.checked}'
					},
					name : 'countsTo2ConsecIdle'
				}, {
					columnWidth : .07,
					xtype : 'checkbox',
					inputValue : 1,
					uncheckedValue : 0,
					reference : 'cbIncludeInWklyOtTotal1',
					name : 'includeInWklyOtTotal'
				}, {
					columnWidth : .07,
					xtype : 'checkbox',
					inputValue : 1,
					uncheckedValue : 0,
					reference : 'cbincludeDayInWklyGuar1',
					name : 'includeDayInWklyGuar'
				}, {
					columnWidth : .07,
					xtype : 'combo',
					selectOnFocus : true,
					valueField : 'consecutiveDayPayBandId',
					displayField : 'payBandName',
					queryMode : 'local',
					forceSelection : true,
					reference : 'payBandCombo1',
					bind : {
						store : '{payBandList}',
						disabled : '{cbIsWork.checked}'
					},
					listConfig : {
						minWidth : 250
					},
					name : 'consecutiveDayPayBandId',
					listeners : {
						change : 'onPayBand1Select'
					}
				}, {
					columnWidth : .07,
					xtype : 'combo',
					selectOnFocus : true,
					valueField : 'payCode',
					displayField : 'payCodeDesc',
					queryMode : 'local',
					forceSelection : true,
					reference : 'payCodeCombo1',
					store : {
						type: 'paycode'
					},
					bind : {
						disabled : '{cbIsWork.checked}'
					},
					listConfig : {
						minWidth : 500
					},
					name : 'payCode'
				}, {
					columnWidth : .07,
					xtype : 'combo',
					selectOnFocus : true,
					valueField : 'value',
					displayField : 'value',
					queryMode : 'local',
					reference : 'payRateSrcCombo1',
					store : {
						type: 'payrate'
					},
					bind : {
						disabled : '{cbIsWork.checked}'
					},
					name : 'payRateSrc'
				}, {
					columnWidth : .07,
					xtype : 'customnumberfield',
					minValue : 0,
					maxLength : 9,
					reference : 'payHoursField1',
					bind : {
						disabled : '{cbIsWork.checked}'
					},
					name : 'payHours'
				}, {
					columnWidth : .07,
					xtype : 'customnumberfield',
					minValue : 0,
					decimalPrecision : 6,
					maxLength : 9,
					reference : 'otPremiumField1',
					bind : {
						disabled : '{cbIsWork.checked}'
					},
					name : 'otPremium'
				}, {
					columnWidth : .07,
					xtype : 'combo',
					selectOnFocus : true,
					valueField : 'pensionCode',
					displayField : 'pensionCodeDesc',
					queryMode : 'local',
					bind : {
						store : '{pensionCodeList}'
					},
					listConfig : {
						minWidth : 250
					},
					reference : 'pensionCodeCombo1',
					name : 'pensionCode'
				}, {
					columnWidth : .07,
					xtype : 'customnumberfield',
					minValue : 0,
					maxLength : 9,
					name : 'pensionHours'
				}

				]
			},
			/* end of second row */

			/* third row */
			{
				xtype : 'form',
				border : false,
				reference : 'dayType2Form',
				defaults : {
					padding : '5 0 0 10'
				},
				layout : {
					type : 'column',
					pack : 'start'
				},
				items : [{
					xtype:'hiddenfield',
					name : 'dayType',
					value : '2'
				},
				{
					xtype:'hiddenfield',
					name : 'consecutiveDayRuleId'
				},
				{
					xtype:'hiddenfield',
					name : 'consecutiveDayRuleDetailId'
				},
			    {
					//columnWidth : .15,
					width : 160,
					maxWidth : 160,
					padding : '5 0 0 0',
					xtype : 'displayfield',
					fieldLabel : '1st day of other wk',
					submitValue : false,
					labelWidth : 160,
					bind : {
						hidden : '{cbIsWork.checked}'
					}
				}, {
					//columnWidth : .15,
					width : 160,
					maxWidth : 160,
					padding : '5 0 0 0',
					xtype : 'displayfield',
					submitValue : false,
					fieldLabel : 'Blank',
					labelWidth : 160,
					bind : {
						hidden : '{!cbIsWork.checked}'
					},
					labelStyle :  'visibility : hidden'
				}, {
					columnWidth : .07,
					xtype : 'checkbox',
					inputValue : 1,
					uncheckedValue : 0,
					reference : 'cbCountsToConsec2',
					bind : {
						disabled : '{cbIsWork.checked}'
					},
					name : 'countsToConsec'
				}, {
					columnWidth : .07,
					xtype : 'checkbox',
					inputValue : 1,
					uncheckedValue : 0,
					reference : 'cbCountsToWorkweek2',
					bind : {
						disabled : '{cbIsWork.checked}'
					},
					name : 'countsToWorkweek'
				}, {
					columnWidth : .07,
					xtype : 'checkbox',
					inputValue : 1,
					uncheckedValue : 0,
					reference : 'cbCountsTo2ConsecIdle2',
					bind : {
						disabled : '{cbIsWork.checked}'
					},
					name : 'countsTo2ConsecIdle'
				}, {
					columnWidth : .07,
					xtype : 'checkbox',
					inputValue : 1,
					uncheckedValue : 0,
					reference : 'cbIncludeInWklyOtTotal2',
					bind : {
						disabled : '{cbIsWork.checked}'
					},
					name : 'includeInWklyOtTotal'
				}, {
					columnWidth : .07,
					xtype : 'checkbox',
					inputValue : 1,
					uncheckedValue : 0,
					reference : 'cbincludeDayInWklyGuar2',
					bind : {
						disabled : '{cbIsWork.checked}'
					},
					name : 'includeDayInWklyGuar'
				}, {
					columnWidth : .07,
					xtype : 'combo',
					selectOnFocus : true,
					valueField : 'consecutiveDayPayBandId',
					displayField : 'payBandName',
					queryMode : 'local',
					forceSelection : true,
					reference : 'payBandCombo2',
					bind : {
						store : '{payBandList}',
						disabled : '{cbIsWork.checked}'
					},
					listConfig : {
						minWidth : 250
					},

					name : 'consecutiveDayPayBandId',
					listeners : {
						change : 'onPayBand2Select'
					}
				}, {
					columnWidth : .07,
					xtype : 'combo',
					selectOnFocus : true,
					valueField : 'payCode',
					displayField : 'payCodeDesc',
					queryMode : 'local',
					forceSelection : true,
					reference : 'payCodeCombo2',
					store : {
						type: 'paycode'
					},
					bind : {
						disabled : '{cbIsWork.checked}'
					},
					listConfig : {
						minWidth : 500
					},
					name : 'payCode'
				}, {
					columnWidth : .07,
					xtype : 'combo',
					selectOnFocus : true,
					valueField : 'value',
					displayField : 'value',
					queryMode : 'local',
					reference : 'payRateSrcCombo2',
					store : {
						type: 'payrate'
					},
					bind : {
						disabled : '{cbIsWork.checked}'
					},
					name : 'payRateSrc'
				}, {
					columnWidth : .07,
					xtype : 'customnumberfield',
					minValue : 0,
					maxLength : 9,
					reference : 'payHoursField2',
					bind : {
						disabled : '{cbIsWork.checked}'
					},
					name : 'payHours'
				}, {
					columnWidth : .07,
					xtype : 'customnumberfield',
					minValue : 0,
					decimalPrecision : 6,
					maxLength : 9,
					reference : 'otPremiumField2',
					bind : {
						disabled : '{cbIsWork.checked}'
					},
					name : 'otPremium'
				}, {
					columnWidth : .07,
					xtype : 'combo',
					selectOnFocus : true,
					valueField : 'pensionCode',
					displayField : 'pensionCodeDesc',
					queryMode : 'local',
					bind : {
						store : '{pensionCodeList}'
					},
					listConfig : {
						minWidth : 250
					},
					reference : 'pensionCodeCombo2',
					name : 'pensionCode'
				}, {
					columnWidth : .07,
					xtype : 'customnumberfield',
					minValue : 0,
					maxLength : 9,
					name : 'pensionHours'
				}

				]
			},
			/* end of third row */

			/* fourth row */
			{
				xtype : 'form',
				border : false,
				reference : 'dayType3Form',
				defaults : {
					padding : '5 0 0 10'
				},
				layout : {
					type : 'column',
					pack : 'start'
				},
				items : [{
					xtype:'hiddenfield',
					name : 'dayType',
					value : '3'
				},
				{
					xtype:'hiddenfield',
					name : 'consecutiveDayRuleId'
				},
				{
					xtype:'hiddenfield',
					name : 'consecutiveDayRuleDetailId'
				},
				{
					//columnWidth : .15,
					width : 160,
					maxWidth : 160,
					padding : '5 0 0 0',
					xtype : 'displayfield',
					fieldLabel : 'Middle of wk',
					submitValue : false,
					labelWidth : 160,
					bind : {
						hidden : '{cbIsWork.checked}'
					}
				}, {
					//columnWidth : .15,
					width : 160,
					maxWidth : 160,
					padding : '5 0 0 0',
					xtype : 'displayfield',
					submitValue : false,
					fieldLabel : 'Blank',
					labelWidth : 160,
					bind : {
						hidden : '{!cbIsWork.checked}'
					},
					labelStyle :  'visibility : hidden'
				}, {
					columnWidth : .07,
					xtype : 'checkbox',
					// padding : '0 0 0 5',
					inputValue : 1,
					uncheckedValue : 0,
					reference : 'cbCountsToConsec3',
					bind : {
						disabled : '{cbIsWork.checked}'
					},
					name : 'countsToConsec'
				}, {
					columnWidth : .07,
					xtype : 'checkbox',
					inputValue : 1,
					uncheckedValue : 0,
					reference : 'cbCountsToWorkweek3',
					bind : {
						disabled : '{cbIsWork.checked}'
					},
					name : 'countsToWorkweek'
				}, {
					columnWidth : .07,
					xtype : 'checkbox',
					inputValue : 1,
					uncheckedValue : 0,
					reference : 'cbCountsTo2ConsecIdle3',
					bind : {
						disabled : '{cbIsWork.checked}'
					},
					name : 'countsTo2ConsecIdle'
				}, {
					columnWidth : .07,
					xtype : 'checkbox',
					inputValue : 1,
					uncheckedValue : 0,
					reference : 'cbIncludeInWklyOtTotal3',
					bind : {
						disabled : '{cbIsWork.checked}'
					},
					name : 'includeInWklyOtTotal'
				}, {
					columnWidth : .07,
					xtype : 'checkbox',
					inputValue : 1,
					uncheckedValue : 0,
					reference : 'cbincludeDayInWklyGuar3',
					bind : {
						disabled : '{cbIsWork.checked}'
					},
					name : 'includeDayInWklyGuar'
				}, {
					columnWidth : .07,
					xtype : 'combo',
					selectOnFocus : true,
					valueField : 'consecutiveDayPayBandId',
					displayField : 'payBandName',
					queryMode : 'local',
					forceSelection : true,
					reference : 'payBandCombo3',
					bind : {
						store : '{payBandList}',
						disabled : '{cbIsWork.checked}'
					},
					listConfig : {
						minWidth : 250
					},

					name : 'consecutiveDayPayBandId',
					listeners : {
						change : 'onPayBand3Select'
					}
				}, {
					columnWidth : .07,
					xtype : 'combo',
					selectOnFocus : true,
					valueField : 'payCode',
					displayField : 'payCodeDesc',
					queryMode : 'local',
					forceSelection : true,
					reference : 'payCodeCombo3',
					store : {
						type: 'paycode'
					},
					bind : {
						disabled : '{cbIsWork.checked}'
					},
					listConfig : {
						minWidth : 500
					},
					name : 'payCode'
				}, {
					columnWidth : .07,
					xtype : 'combo',
					selectOnFocus : true,
					valueField : 'value',
					displayField : 'value',
					queryMode : 'local',
					reference : 'payRateSrcCombo3',
					store : {
						type: 'payrate'
					},
					bind : {
						disabled : '{cbIsWork.checked}'
					},
					name : 'payRateSrc'
				}, {
					columnWidth : .07,
					xtype : 'customnumberfield',
					minValue : 0,
					maxLength : 9,
					reference : 'payHoursField3',
					bind : {
						disabled : '{cbIsWork.checked}'
					},
					name : 'payHours'
				}, {
					columnWidth : .07,
					xtype : 'customnumberfield',
					minValue : 0,
					decimalPrecision : 6,
					maxLength : 9,
					reference : 'otPremiumField3',
					bind : {
						disabled : '{cbIsWork.checked}'
					},
					name : 'otPremium'
				}, {
					columnWidth : .07,
					xtype : 'combo',
					selectOnFocus : true,
					valueField : 'pensionCode',
					displayField : 'pensionCodeDesc',
					queryMode : 'local',
					bind : {
						store : '{pensionCodeList}'
					},
					listConfig : {
						minWidth : 250
					},
					reference : 'pensionCodeCombo3',
					name : 'pensionCode'
				}, {
					columnWidth : .07,
					xtype : 'customnumberfield',
					minValue : 0,
					maxLength : 9,
					name : 'pensionHours'
				}

				]
			},
			/* end of fourth row */

			/* fifth row */
			{
				xtype : 'form',
				border : false,
				reference : 'dayType4Form',
				defaults : {
					padding : '5 0 0 10'
				},
				layout : {
					type : 'column',
					pack : 'start'
				},
				items : [ {
					xtype:'hiddenfield',
					name : 'dayType',
					value : '4'
				},
				{
					xtype:'hiddenfield',
					name : 'consecutiveDayRuleId'
				},
				{
					xtype:'hiddenfield',
					name : 'consecutiveDayRuleDetailId'
				},
				{
					//columnWidth : .15,
					width : 160,
					maxWidth : 160,
					padding : '5 0 0 0',
					xtype : 'displayfield',
					fieldLabel : 'Unworked Sunday',
					submitValue : false,
					labelWidth : 160,
					bind : {
						hidden : '{cbIsWork.checked}'
					}
				}, {
					//columnWidth : .15,
					width : 160,
					maxWidth : 160,
					padding : '5 0 0 0',
					xtype : 'displayfield',
					submitValue : false,
					fieldLabel : 'Blank',
					labelWidth : 160,
					bind : {
						hidden : '{!cbIsWork.checked}'
					},
					labelStyle :  'visibility : hidden'
				}, {
					columnWidth : .07,
					xtype : 'checkbox',
					inputValue : 1,
					uncheckedValue : 0,
					reference : 'cbCountsToConsec4',
					bind : {
						disabled : '{cbIsWork.checked}'
					},
					name : 'countsToConsec'
				}, {
					columnWidth : .07,
					xtype : 'checkbox',
					inputValue : 1,
					uncheckedValue : 0,
					reference : 'cbCountsToWorkweek4',
					bind : {
						disabled : '{cbIsWork.checked}'
					},
					name : 'countsToWorkweek'
				}, {
					columnWidth : .07,
					xtype : 'checkbox',
					inputValue : 1,
					uncheckedValue : 0,
					reference : 'cbCountsTo2ConsecIdle4',
					bind : {
						disabled : '{cbIsWork.checked}'
					},
					name : 'countsTo2ConsecIdle'
				}, {
					columnWidth : .07,
					xtype : 'checkbox',
					inputValue : 1,
					uncheckedValue : 0,
					reference : 'cbIncludeInWklyOtTotal4',
					bind : {
						disabled : '{cbIsWork.checked}'
					},
					name : 'includeInWklyOtTotal'

				}, {
					columnWidth : .07,
					xtype : 'checkbox',
					inputValue : 1,
					uncheckedValue : 0,
					reference : 'cbincludeDayInWklyGuar4',
					bind : {
						disabled : '{cbIsWork.checked}'
					},
					name : 'includeDayInWklyGuar'
				}, {
					columnWidth : .07,
					xtype : 'combo',
					selectOnFocus : true,
					valueField : 'consecutiveDayPayBandId',
					displayField : 'payBandName',
					queryMode : 'local',
					forceSelection : true,
					reference : 'payBandCombo4',
					bind : {
						store : '{payBandList}',
						disabled : '{cbIsWork.checked}'
					},
					listConfig : {
						minWidth : 250
					},

					name : 'consecutiveDayPayBandId',
					listeners : {
						change : 'onPayBand4Select'
					}
				}, {
					columnWidth : .07,
					xtype : 'combo',
					selectOnFocus : true,
					valueField : 'payCode',
					displayField : 'payCodeDesc',
					queryMode : 'local',
					forceSelection : true,
					reference : 'payCodeCombo4',
					store : {
						type: 'paycode'
					},
					bind : {
						disabled : '{cbIsWork.checked}'
					},
					listConfig : {
						minWidth : 500
					},
					name : 'payCode'
				}, {
					columnWidth : .07,
					xtype : 'combo',
					selectOnFocus : true,
					valueField : 'value',
					displayField : 'value',
					queryMode : 'local',
					reference : 'payRateSrcCombo4',
					store : {
						type: 'payrate'
					},
					bind : {
						disabled : '{cbIsWork.checked}'
					},
					name : 'payRateSrc'
				}, {
					columnWidth : .07,
					xtype : 'customnumberfield',
					minValue : 0,
					maxLength : 9,
					reference : 'payHoursField4',
					bind : {
						disabled : '{cbIsWork.checked}'
					},
					name : 'payHours'
				}, {
					columnWidth : .07,
					xtype : 'customnumberfield',
					minValue : 0,
					decimalPrecision : 6,
					maxLength : 9,
					reference : 'otPremiumField4',
					bind : {
						disabled : '{cbIsWork.checked}'
					},
					name : 'otPremium'
				}, {
					columnWidth : .07,
					xtype : 'combo',
					selectOnFocus : true,
					valueField : 'pensionCode',
					displayField : 'pensionCodeDesc',
					queryMode : 'local',
					bind : {
						store : '{pensionCodeList}'
					},
					listConfig : {
						minWidth : 250
					},
					reference : 'pensionCodeCombo4',
					name : 'pensionCode'
				}, {
					columnWidth : .07,
					xtype : 'customnumberfield',
					minValue : 0,
					maxLength : 9,
					name : 'pensionHours'
				}

				]
			} ]
		},
		/* end of fifth row */
		{
			xtype : 'container',
			layout : 'hbox',
			padding : '5 5 0 10',
			items : [ {
				xtype : 'displayfield',
				submitValue : false,
				fieldLabel : 'Last updated By'
			}, {
				xtype : 'displayfield',
				submitValue : false,
				name : 'userId'
			}, {
				xtype : 'displayfield',
				submitValue : false,
				labelSeparator : '',
				margin : '0 0 0 10',
				labelWidth : 15,
				fieldLabel : ' @ '
			}, {
				xtype : 'displayfield',
				submitValue : false,
				margin : '0 0 0 10',
				name : 'updateDatetime'
			} ]
		} ]

	}

	]

});