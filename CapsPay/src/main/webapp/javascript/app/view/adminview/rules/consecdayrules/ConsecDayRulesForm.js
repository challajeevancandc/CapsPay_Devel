/**
 * ConsecDayRules form view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.rules.consecdayrules.ConsecDayRulesForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : [ 'CapsPay.view.common.CustomForm' ],
	xtype : 'rules-consecdayrulesform',
	bodyPadding : '10 10 10 10',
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
		reference : 'consecdayruleform',
		items : [ {
			xtype : 'fieldset',
			border : '0 0 1 0',
			items : [ {
				xtype : 'customtextfield',
				fieldLabel : 'Rule Name',
				maxWidth : 640,
				allowBlank : false,
				maxLength : 45,
				name : 'ruleName'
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
					maxLength : 2,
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
					maxLength : 2,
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
					name : 'idleBeforeAfterOK'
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
					name : 'mustBeDay15',
				}, {
					xtype : 'customnumberfield',
					fieldLabel : 'Rounding mins',
					labelWidth : 140,
					margin : '0 0 0 10',
					width : '30%',
					maxWidth : 220,
					allowDecimals : false,
					hideTrigger : true,
					name : 'roundingMins',
					value : '0'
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
		reference : 'consecdayruledetailsform',
		items : [ {
			xtype : 'fieldset',
			margin : '0 0 0 0',
			border : '0 0 0 0',
			items : [ {
				xtype : 'fieldcontainer',
				fieldLabel : 'Effective Date',
				layout : 'hbox',
				defaults : {
					padding : '0 0 0 0'
				},
				items : [ {
					xtype : 'datefield',
					width : 100,
					allowBlank : false,
					format : Helper.getDefaultDateFormat(),
					// padding : '0 0 0 0',
					name : 'effectiveDate'
				}, {
					xtype : 'combo',
					selectOnFocus : true,
					width : 100,
					padding : '0 0 0 10',
					valueField : 'id',
					displayField : 'value',
					queryMode : 'local',
					name : 'effectiveDate'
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
					columnWidth : .15,
					maxWidth : 160,
					padding : '5 0 0 0',
					xtype : 'displayfield',
					labelWidth : 160,
					fieldLabel : 'Day Type'
				}, {
					columnWidth : .07,
					xtype : 'label',
					text : 'Counts To Consec'
				}, {
					columnWidth : .07,
					xtype : 'label',
					text : 'Counts To WOrk week'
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
				xtype : 'container',
				reference : 'refdayof1stwk',
				defaults : {
					padding : '5 0 0 10'
				},
				layout : {
					type : 'column',
					pack : 'start'
				},
				items : [ {
					columnWidth : .15,
					maxWidth : 160,
					padding : '5 0 0 0',
					xtype : 'displayfield',
					fieldLabel : '1st day of 1st wk',
					labelWidth : 160,
					bind : {
						hidden : '{cbIsWork.checked}'
					},
				}, {
					columnWidth : .15,
					maxWidth : 160,
					padding : '5 0 0 0',
					xtype : 'displayfield',
					fieldLabel : 'Work',
					labelWidth : 160,
					bind : {
						hidden : '{!cbIsWork.checked}'
					},
					visibile : false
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
					valueField : 'id',
					displayField : 'payBandName',
					queryMode : 'local',
					forceSelection : true,
					reference : 'cbPayBandName1',
					bind : {
						store : '{payBandList}',
						disabled : '{cbIsWork.checked}'
					},
					listConfig : {
						minWidth : 250
					},

					name : 'payBandName'
				}, {
					columnWidth : .07,
					xtype : 'combo',
					selectOnFocus : true,
					valueField : 'payCode',
					displayField : 'payCodeDesc',
					queryMode : 'local',
					forceSelection : true,
					reference : 'cbPayCode1',
					bind : {
						store : '{payCodeList}',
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
					reference : 'cbPayRateSrc1',
					bind : {
						store : '{payRateSrcList}',
						disabled : '{cbIsWork.checked}'
					},
					name : 'payRateSrc'
				}, {
					columnWidth : .07,
					xtype : 'numberfield',
					hideTrigger : true,
					maxLength : 9,
					reference : 'cbPayHours1',
					bind : {
						disabled : '{cbIsWork.checked}'
					},
					name : 'payHours'
				}, {
					columnWidth : .07,
					xtype : 'numberfield',
					hideTrigger : true,
					maxLength : 9,
					reference : 'cbOTPremium1',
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
					name : 'pensionCode'
				}, {
					columnWidth : .07,
					xtype : 'numberfield',
					hideTrigger : true,
					maxLength : 9,
					name : 'pensionHours'
				}

				]
			},
			/* end of second row */

			/* third row */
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
					columnWidth : .15,
					maxWidth : 160,
					padding : '5 0 0 0',
					xtype : 'displayfield',
					fieldLabel : '1st day of other wk',
					labelWidth : 160,
					bind : {
						hidden : '{cbIsWork.checked}'
					},
				}, {
					columnWidth : .15,
					maxWidth : 160,
					padding : '5 0 0 5',
					xtype : 'displayfield',
					fieldLabel : '',
					labelWidth : 160,
					bind : {
						hidden : '{!cbIsWork.checked}'
					},
					visibile : false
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
					valueField : 'id',
					displayField : 'payBandName',
					queryMode : 'local',
					forceSelection : true,
					reference : 'cbPayBandName2',
					bind : {
						store : '{payBandList}',
						disabled : '{cbIsWork.checked}'
					},
					listConfig : {
						minWidth : 250
					},

					name : 'payBandName'
				}, {
					columnWidth : .07,
					xtype : 'combo',
					selectOnFocus : true,
					valueField : 'payCode',
					displayField : 'payCodeDesc',
					queryMode : 'local',
					forceSelection : true,
					reference : 'cbPayCode2',
					bind : {
						store : '{payCodeList}',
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
					reference : 'cbPayRateSrc2',
					bind : {
						store : '{payRateSrcList}',
						disabled : '{cbIsWork.checked}'
					},
					name : 'payRateSrc'
				}, {
					columnWidth : .07,
					xtype : 'numberfield',
					hideTrigger : true,
					maxLength : 9,
					reference : 'cbPayHours2',
					bind : {
						disabled : '{cbIsWork.checked}'
					},
					name : 'payHours'
				}, {
					columnWidth : .07,
					xtype : 'numberfield',
					hideTrigger : true,
					maxLength : 9,
					reference : 'cbOTPremium2',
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
					name : 'pensionCode'
				}, {
					columnWidth : .07,
					xtype : 'numberfield',
					hideTrigger : true,
					maxLength : 9,
					name : 'pensionHours'
				}

				]
			},
			/* end of third row */

			/* fourth row */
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
					columnWidth : .15,
					maxWidth : 160,
					padding : '5 0 0 0',
					xtype : 'displayfield',
					fieldLabel : 'Middle of wk',
					labelWidth : 160,
					bind : {
						hidden : '{cbIsWork.checked}'
					},
				}, {
					columnWidth : .15,
					maxWidth : 160,
					padding : '5 0 0 5',
					xtype : 'displayfield',
					fieldLabel : '',
					labelWidth : 160,
					bind : {
						hidden : '{!cbIsWork.checked}'
					},
					visibile : false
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
					valueField : 'id',
					displayField : 'payBandName',
					queryMode : 'local',
					forceSelection : true,
					reference : 'cbPayBandName3',
					bind : {
						store : '{payBandList}',
						disabled : '{cbIsWork.checked}'
					},
					listConfig : {
						minWidth : 250
					},

					name : 'payBandName'
				}, {
					columnWidth : .07,
					xtype : 'combo',
					selectOnFocus : true,
					valueField : 'payCode',
					displayField : 'payCodeDesc',
					queryMode : 'local',
					forceSelection : true,
					reference : 'cbPayCode3',
					bind : {
						store : '{payCodeList}',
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
					reference : 'cbPayRateSrc3',
					bind : {
						store : '{payRateSrcList}',
						disabled : '{cbIsWork.checked}'
					},
					name : 'payRateSrc'
				}, {
					columnWidth : .07,
					xtype : 'numberfield',
					hideTrigger : true,
					maxLength : 9,
					reference : 'cbPayHours3',
					bind : {
						disabled : '{cbIsWork.checked}'
					},
					name : 'payHours'
				}, {
					columnWidth : .07,
					xtype : 'numberfield',
					hideTrigger : true,
					maxLength : 9,
					reference : 'cbOTPremium3',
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
					name : 'pensionCode'
				}, {
					columnWidth : .07,
					xtype : 'numberfield',
					hideTrigger : true,
					maxLength : 9,
					name : 'pensionHours'
				}

				]
			},
			/* end of fourth row */

			/* fifth row */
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
					columnWidth : .15,
					maxWidth : 160,
					padding : '5 0 0 0',
					xtype : 'displayfield',
					fieldLabel : 'Unworked Sunday',
					labelWidth : 160,
					bind : {
						hidden : '{cbIsWork.checked}'
					},
				}, {
					columnWidth : .15,
					maxWidth : 160,
					padding : '5 0 0 5',
					xtype : 'displayfield',
					fieldLabel : '',
					labelWidth : 160,
					bind : {
						hidden : '{!cbIsWork.checked}'
					},
					visibile : false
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
					valueField : 'id',
					displayField : 'payBandName',
					queryMode : 'local',
					forceSelection : true,
					reference : 'cbPayBandName4',
					bind : {
						store : '{payBandList}',
						disabled : '{cbIsWork.checked}'
					},
					listConfig : {
						minWidth : 250
					},

					name : 'payBandName'
				}, {
					columnWidth : .07,
					xtype : 'combo',
					selectOnFocus : true,
					valueField : 'payCode',
					displayField : 'payCodeDesc',
					queryMode : 'local',
					forceSelection : true,
					reference : 'cbPayCode4',
					bind : {
						store : '{payCodeList}',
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
					reference : 'cbPayRateSrc4',
					bind : {
						store : '{payRateSrcList}',
						disabled : '{cbIsWork.checked}'
					},
					name : 'payRateSrc'
				}, {
					columnWidth : .07,
					xtype : 'numberfield',
					hideTrigger : true,
					maxLength : 9,
					reference : 'cbPayHours4',
					bind : {
						disabled : '{cbIsWork.checked}'
					},
					name : 'payHours'
				}, {
					columnWidth : .07,
					xtype : 'numberfield',
					hideTrigger : true,
					maxLength : 9,
					reference : 'cbOTPremium4',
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
					name : 'pensionCode'
				}, {
					columnWidth : .07,
					xtype : 'numberfield',
					hideTrigger : true,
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
			padding : '5 5 0 0',
			items : [ {
				xtype : 'displayfield',
				fieldLabel : 'Last updated By'
			}, {
				xtype : 'displayfield',
				name : 'updateUser'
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
			} ]
		} ]

	},

	]

});