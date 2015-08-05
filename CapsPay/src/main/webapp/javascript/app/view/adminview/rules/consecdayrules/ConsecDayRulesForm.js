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
	isDuplicateBtn:true,
	layout : {
		type : 'vbox',
		align : 'stretch',
		pack : 'start'
	},
	items : [

	{
		xtype : 'form',
		border : false,
		reference : 'consecdayruleform',
		items : [ {
			xtype : 'customtextfield',
			fieldLabel : 'Rule Name',
			style : 'width:50% !important',
			labelWidth : 170,
			allowBlank : false,
			maxLength : 45,
			name : 'ruleName'
		}, {
			xtype : 'customtextarea',
			fieldLabel : 'Description',
			style : 'width:60% !important',
			labelWidth : 170,
			allowBlank : false,
			maxLength : 255,
			name : 'description'
		}, {

			xtype : 'fieldcontainer',
			anchor : '100%',
			layout : 'hbox',
			defaults : {
				// labelAlign : 'top',
				labelSeparator : '',
			// padding : '0 0 0 10'
			},

			items : [ {
				xtype : 'checkbox',
				fieldLabel : 'Is Active',
				labelWidth : 170,
				inputValue : 1,
				uncheckedValue : 0,
				name : 'isActive'
			}, {
				xtype : 'numberfield',
				hideTrigger : true,
				fieldLabel : 'Must work day(s) before',
				labelWidth : 150,
				width : '25%',
				maxWidth : 200,
				maxLength : 2,
				name : 'mustWorkBefore'
			}, {
				xtype : 'numberfield',
				hideTrigger : true,
				labelWidth : 130,
				fieldLabel : 'Must work day(s) after',
				width : '25%',
				margin : '0 0 0 10',
				maxWidth : 200,
				maxLength : 2,
				name : 'mustWorkAfter'
			}, {
				xtype : 'checkbox',
				labelWidth : 150,
				fieldLabel : 'Idle also Ok Before/After',
				width : '25%',
				inputValue : 1,
				uncheckedValue : 0,
				maxWidth : 130,
				margin : '0 0 0 10',
				name : 'idleBeforeAfterOK'
			} ]
		}, {

			xtype : 'fieldcontainer',
			anchor : '100%',
			layout : 'hbox',
			defaults : {
				// labelAlign : 'top',
				labelSeparator : '',
			// padding : '0 0 0 10'
			},
			items : [ {
				xtype : 'checkbox',
				fieldLabel : 'Any 2 Idle Days Break Wk',
				labelWidth : 170,
				inputValue : 1,
				uncheckedValue : 0,
				name : 'any2IdleDaysBreakWk'
			}, {
				xtype : 'checkbox',
				fieldLabel : 'Must be day 1-5',
				labelWidth : 150,
				inputValue : 1,
				uncheckedValue : 0,
				name : 'mustBeDay15'
			}, {
				xtype : 'numberfield',
				hideTrigger : true,
				labelWidth : 130,
				fieldLabel : 'Rounding mins',
				width : '25%',
				margin : '0 0 0 20',
				maxWidth : 200,
				name : 'roundingMins'
			}, {
				xtype : 'checkbox',
				width : '30%',
				labelWidth : 150,
				margin : '0 0 0 10',
				inputValue : 1,
				uncheckedValue : 0,
				fieldLabel : 'Is Work',
				name : 'isWork'
			} ]
		} ]

	},

	{
		xtype : 'form',
		border : false,
		reference : 'consecdayruledetailsform',
		items : [

		{
			xtype : 'fieldcontainer',
			fieldLabel : 'Effective Date',
			labelWidth : 170,
			layout : 'hbox',
			defaults : {
				padding : '0 0 0 0'
			},
			items : [ {
				xtype : 'datefield',
				width : '15%',
				// padding : '0 0 0 0',
				name : 'effectiveDate'
			}, {
				xtype : 'combo',
				width : '15%',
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
				maxWidth: 160,
				padding : '5 0 0 0',
				xtype : 'label',
				text : 'Day Type'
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
			defaults : {
				padding : '5 0 0 10'
			},
			layout : {
				type : 'column',
				pack : 'start'
			},
			items : [ {
				columnWidth : .15,
				maxWidth: 160,
				padding : '5 0 0 0',
				xtype : 'label',
				text : '1st day of 1st wk'
			}, {
				columnWidth : .07,
				xtype : 'checkbox',
				inputValue : 1,
				uncheckedValue : 0,
				name : 'countsToConsec'
			}, {
				columnWidth : .07,
				xtype : 'checkbox',
				inputValue : 1,
				uncheckedValue : 0,
				name : 'countsToWorkweek'
			}, {
				columnWidth : .07,
				xtype : 'checkbox',
				inputValue : 1,
				uncheckedValue : 0,
				name : 'countsTo2ConsecIdle'
			}, {
				columnWidth : .07,
				xtype : 'checkbox',
				inputValue : 1,
				uncheckedValue : 0,
				name : 'includeInWklyOtTotal'
			}, {
				columnWidth : .07,
				xtype : 'checkbox',
				inputValue : 1,
				uncheckedValue : 0,
				name : 'includeDayInWklyGuar'
			}, {
				columnWidth : .07,
				xtype : 'combo',
				valueField : 'id',
				displayField : 'payBandName',
				queryMode : 'local',
				forceSelection : true,
				bind : {
					store : '{payBandList}'
				},
				listConfig : {
					minWidth : 250
				},
				name : 'payBandName'
			}, {
				columnWidth : .07,
				xtype : 'combo',
				valueField : 'payCode',
				displayField : 'payCodeDesc',
				queryMode : 'local',
				forceSelection : true,
				bind : {
					store : '{payCodeList}'
				},
				listConfig : {
					minWidth : 500
				},
				name : 'payCode'
			}, {
				columnWidth : .07,
				xtype : 'combo',
				valueField : 'value',
				displayField : 'value',
				queryMode : 'local',
				bind : {
					store : '{payRateSrcList}'
				},
				name : 'payRateSrc'
			}, {
				columnWidth : .07,
				xtype : 'numberfield',
				hideTrigger : true,
				maxLength : 9,
				name : 'payHours'
			}, {
				columnWidth : .07,
				xtype : 'numberfield',
				hideTrigger : true,
				maxLength : 9,
				name : 'otPremium'
			}, {
				columnWidth : .07,
				xtype : 'combo',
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
				maxWidth: 160,
				padding : '5 0 0 0',
				xtype : 'label',
				text : '1st day of other wk'
			}, {
				columnWidth : .07,
				xtype : 'checkbox',
				inputValue : 1,
				uncheckedValue : 0,
				name : 'countsToConsec'
			}, {
				columnWidth : .07,
				xtype : 'checkbox',
				inputValue : 1,
				uncheckedValue : 0,
				name : 'countsToWorkweek'
			}, {
				columnWidth : .07,
				xtype : 'checkbox',
				inputValue : 1,
				uncheckedValue : 0,
				name : 'countsTo2ConsecIdle'
			}, {
				columnWidth : .07,
				xtype : 'checkbox',
				inputValue : 1,
				uncheckedValue : 0,
				name : 'includeInWklyOtTotal'
			}, {
				columnWidth : .07,
				xtype : 'checkbox',
				inputValue : 1,
				uncheckedValue : 0,
				name : 'includeDayInWklyGuar'
			}, {
				columnWidth : .07,
				xtype : 'combo',
				valueField : 'id',
				displayField : 'payBandName',
				queryMode : 'local',
				forceSelection : true,
				bind : {
					store : '{payBandList}'
				},
				listConfig : {
					minWidth : 250
				},
				name : 'payBandName'
			}, {
				columnWidth : .07,
				xtype : 'combo',
				valueField : 'payCode',
				displayField : 'payCodeDesc',
				queryMode : 'local',
				forceSelection : true,
				bind : {
					store : '{payCodeList}'
				},
				listConfig : {
					minWidth : 500
				},
				name : 'payCode'
			}, {
				columnWidth : .07,
				xtype : 'combo',
				valueField : 'value',
				displayField : 'value',
				queryMode : 'local',
				bind : {
					store : '{payRateSrcList}'
				},
				name : 'payRateSrc'
			}, {
				columnWidth : .07,
				xtype : 'numberfield',
				hideTrigger : true,
				maxLength : 9,
				name : 'payHours'
			}, {
				columnWidth : .07,
				xtype : 'numberfield',
				hideTrigger : true,
				maxLength : 9,
				name : 'otPremium'
			}, {
				columnWidth : .07,
				xtype : 'combo',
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
				maxWidth: 160,
				padding : '5 0 0 0',
				xtype : 'label',
				text : 'Middle of wk'
			}, {
				columnWidth : .07,
				xtype : 'checkbox',
				inputValue : 1,
				uncheckedValue : 0,
				name : 'countsToConsec'
			}, {
				columnWidth : .07,
				xtype : 'checkbox',
				inputValue : 1,
				uncheckedValue : 0,
				name : 'countsToWorkweek'
			}, {
				columnWidth : .07,
				xtype : 'checkbox',
				inputValue : 1,
				uncheckedValue : 0,
				name : 'countsTo2ConsecIdle'
			}, {
				columnWidth : .07,
				xtype : 'checkbox',
				inputValue : 1,
				uncheckedValue : 0,
				name : 'includeInWklyOtTotal'
			}, {
				columnWidth : .07,
				xtype : 'checkbox',
				inputValue : 1,
				uncheckedValue : 0,
				name : 'includeDayInWklyGuar'
			}, {
				columnWidth : .07,
				xtype : 'combo',
				valueField : 'id',
				displayField : 'payBandName',
				queryMode : 'local',
				forceSelection : true,
				bind : {
					store : '{payBandList}'
				},
				listConfig : {
					minWidth : 500
				},
				name : 'payBandName'
			}, {
				columnWidth : .07,
				xtype : 'combo',
				valueField : 'payCode',
				displayField : 'payCodeDesc',
				queryMode : 'local',
				forceSelection : true,
				bind : {
					store : '{payCodeList}'
				},
				listConfig : {
					minWidth : 250
				},
				name : 'payCode'
			}, {
				columnWidth : .07,
				xtype : 'combo',
				valueField : 'value',
				displayField : 'value',
				queryMode : 'local',
				bind : {
					store : '{payRateSrcList}'
				},
				name : 'payRateSrc'
			}, {
				columnWidth : .07,
				xtype : 'numberfield',
				hideTrigger : true,
				maxLength : 9,
				name : 'payHours'
			}, {
				columnWidth : .07,
				xtype : 'numberfield',
				hideTrigger : true,
				maxLength : 9,
				name : 'otPremium'
			}, {
				columnWidth : .07,
				xtype : 'combo',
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
				maxWidth: 160,
				padding : '5 0 0 0',
				xtype : 'label',
				text : 'Unworked Sunday'
			}, {
				columnWidth : .07,
				xtype : 'checkbox',
				inputValue : 1,
				uncheckedValue : 0,
				name : 'countsToConsec'
			}, {
				columnWidth : .07,
				xtype : 'checkbox',
				inputValue : 1,
				uncheckedValue : 0,
				name : 'countsToWorkweek'
			}, {
				columnWidth : .07,
				xtype : 'checkbox',
				inputValue : 1,
				uncheckedValue : 0,
				name : 'countsTo2ConsecIdle'
			}, {
				columnWidth : .07,
				xtype : 'checkbox',
				inputValue : 1,
				uncheckedValue : 0,
				name : 'includeInWklyOtTotal'
			}, {
				columnWidth : .07,
				xtype : 'checkbox',
				inputValue : 1,
				uncheckedValue : 0,
				name : 'includeDayInWklyGuar'
			}, {
				columnWidth : .07,
				xtype : 'combo',
				valueField : 'id',
				displayField : 'payBandName',
				queryMode : 'local',
				forceSelection : true,
				bind : {
					store : '{payBandList}'
				},
				listConfig : {
					minWidth : 250
				},
				name : 'payBandName'
			}, {
				columnWidth : .07,
				xtype : 'combo',
				valueField : 'payCode',
				displayField : 'payCodeDesc',
				queryMode : 'local',
				forceSelection : true,
				bind : {
					store : '{payCodeList}'
				},
				listConfig : {
					minWidth : 500
				},
				name : 'payCode'
			}, {
				columnWidth : .07,
				xtype : 'combo',
				valueField : 'value',
				displayField : 'value',
				queryMode : 'local',
				bind : {
					store : '{payRateSrcList}'
				},
				name : 'payRateSrc'
			}, {
				columnWidth : .07,
				xtype : 'numberfield',
				hideTrigger : true,
				maxLength : 9,
				name : 'payHours'
			}, {
				columnWidth : .07,
				xtype : 'numberfield',
				hideTrigger : true,
				maxLength : 9,
				name : 'otPremium'
			}, {
				columnWidth : .07,
				xtype : 'combo',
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
		/* end of fifth row */
		{
			xtype : 'container',
			layout : 'hbox',
			padding : '5 5 0 0',
			// anchor : '80%',
			items : [ {
				xtype : 'displayfield',
				fieldLabel : 'Last updated By'
			}, {
				xtype : 'tbspacer',
				width : 5
			}, {
				xtype : 'displayfield',
				name : 'updateUser'
			}, {
				xtype : 'tbspacer',
				width : 50
			}, {
				xtype : 'label',
				text : ' @ '
			}, {
				xtype : 'tbspacer',
				width : 5
			}, {
				xtype : 'displayfield',
				fieldLabel : '',
				name : 'updateDatetime'
			} ]
		}
		]

	},

	]

});