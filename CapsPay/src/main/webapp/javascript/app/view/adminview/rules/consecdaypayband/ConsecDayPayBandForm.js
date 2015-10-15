/**
 * Consec Day Pay Band form view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.rules.consecdaypayband.ConsecDayPayBandForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : [ 'CapsPay.view.common.CustomForm' ],
	xtype : 'rules-consecdaypaybandform',
	bodyPadding : '5 0 5 10',
	autoScroll : true,
	isDuplicateBtn:true,
	layout : {
		type : 'vbox',
		align : 'stretch',
		pack : 'start'
	},
	fieldDefaults : {
		labelSeparator : ''
	},
	items : [{
		xtype : 'customtextfield',
		fieldLabel : 'ConsecutiveDay PayBand Id',
		hidden : true,
		name : 'consecutiveDayPayBandId',
		anchor : '70%'
	}, {
		xtype : 'customtextfield',
		fieldLabel : 'UpdateCount',
		hidden : true,
		name : 'updateCount',
		anchor : '70%'
	},{
		xtype : 'form',
		border : false,
		reference : 'consecdaypaybandform',
		items : [ {
			xtype : 'customtextfield',
			fieldLabel : 'Incr Name',
			width : '55%',
			maxWIdth : 450,
			labelWidth : 100,
			name : 'payBandName'
		}, {
			xtype : 'customtextarea',
			fieldLabel : 'Description',
			width : '55%',
			maxWIdth : 450,
			labelWidth : 100,
			name : 'description'
		}, {
			xtype : 'checkbox',
			fieldLabel : 'Is Active',
			labelWidth : 100,
			name : 'isActive'
		} ]

	}, {
		xtype : 'form',
		border : false,
		reference : 'consecdaypaybanddetailsform',
		items : [ {
			xtype : 'fieldcontainer',
			fieldLabel : 'Effective Date',
			labelWidth : 100,
			layout : 'hbox',
			defaults : {
				padding : '0 0 0 10'
			},
			items : [ {
				xtype : 'datefield',
				//width : '15%',
				width : 100,
				format : Helper.getDefaultDateFormat(),
				padding : '0 0 0 0',
				name : 'effectiveDate'
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				width : '15%',
				maxWidth : 150,
				// padding:'0 0 0 10',
				valueField : 'id',
				displayField : 'value',
				queryMode : 'local',
				name : ''
			} ]
		},
		/* first row */
		{
			xtype : 'container',
//			border : '1 0 0 0',
			style : 'padding-top : 10px;',
			/*
			 * bodyStyle : { paddingTop : 10 },
			 */
			layout : 'hbox',
			items : [
			         {
				columnWidth : .19,
				xtype : 'container',
				maxWidth : 190,
				layout : {
					type : 'vbox',
					align : 'stretch'
				},
				defaults : {
					maxWidth : 190
				},
				items : [ {
					xtype : 'displayfield',
					fieldLabel : 'Band',
//					labelStyle : 'visibility : hidden;',
					value : 'Repeat Count'
				}, {
					xtype : 'numberfield',
					fieldLabel : '1',
					hideTrigger : true,
					maxLength : 2,
					name:'bandRepeatCount'
				}, {
					xtype : 'numberfield',
					fieldLabel : '2',
					hideTrigger : true,
					maxLength : 2,
					name:'bandRepeatCount'
				}, {
					xtype : 'numberfield',
					fieldLabel : '3',
					hideTrigger : true,
					maxLength : 2,
					name:'bandRepeatCount'
				}, {
					xtype : 'numberfield',
					fieldLabel : '4',
					hideTrigger : true,
					maxLength : 2,
					name:'bandRepeatCount'
				} ]
			},{
				columnWidth : .09,
				xtype : 'container',
				margin : '0 0 0 10',
				maxWidth : 90,
				layout : {
					type : 'vbox',
					align : 'stretch'
				},
				defaults : {
					maxWidth : 90
				},
				items : [ {
					xtype : 'displayfield',
					fieldLabel : 'Elapsed Hours',
				}, {
					xtype : 'numberfield',
					hideTrigger : true,
					maxLength : 2,
					name:'elapsedHrs'
				}, {
					xtype : 'numberfield',
					hideTrigger : true,
					maxLength : 2,
					name:'elapsedHrs'
				}, {
					xtype : 'numberfield',
					hideTrigger : true,
					maxLength : 2,
					name:'elapsedHrs'
				}, {
					xtype : 'numberfield',
					hideTrigger : true,
					maxLength : 2,
					name:'elapsedHrs'
				} ]
			}, {
				columnWidth : .10,
				xtype : 'container',
				margin : '0 0 0 10',
				maxWidth : 100,
				layout : {
					type : 'vbox',
					align : 'stretch'
				},
				defaults : {
					maxWidth : 100
				},
				items : [ {
					xtype : 'displayfield',
					fieldLabel : 'Pay Code'
				}, {
					xtype : 'combo',
					selectOnFocus : true,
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
					xtype : 'combo',
					selectOnFocus : true,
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
					xtype : 'combo',
					selectOnFocus : true,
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
					xtype : 'combo',
					selectOnFocus : true,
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
				}]
			},{
				columnWidth : .09,
				xtype : 'container',
				margin : '0 0 0 10',
				maxWidth : 90,
				layout : {
					type : 'vbox',
					align : 'stretch'
				},
				defaults : {
					maxWidth : 90
				},
				items : [ {
					xtype : 'displayfield',
					fieldLabel : 'Pay Rate Src'
				}, {
					xtype : 'combo',
					selectOnFocus : true,
					valueField : 'value',
					displayField : 'value',
					queryMode : 'local',
					forceSelection : true,
					bind : {
						store : '{payRateSrcList}'
					},
					name : 'payRateSrc'
				}, {
					xtype : 'combo',
					selectOnFocus : true,
					valueField : 'value',
					displayField : 'value',
					queryMode : 'local',
					forceSelection : true,
					bind : {
						store : '{payRateSrcList}'
					},
					name : 'payRateSrc'
				}, {
					xtype : 'combo',
					selectOnFocus : true,
					valueField : 'value',
					displayField : 'value',
					queryMode : 'local',
					forceSelection : true,
					bind : {
						store : '{payRateSrcList}'
					},
					name : 'payRateSrc'
				}, {
					xtype : 'combo',
					selectOnFocus : true,
					valueField : 'value',
					displayField : 'value',
					queryMode : 'local',
					forceSelection : true,
					bind : {
						store : '{payRateSrcList}'
					},
					name : 'payRateSrc'
				}]
			},
			{
				columnWidth : .08,
				xtype : 'container',
				margin : '0 0 0 10',
				maxWidth : 80,
				layout : {
					type : 'vbox',
					align : 'stretch'
				},
				defaults : {
					maxWidth : 80
				},
				items : [ {
					xtype : 'displayfield',
					fieldLabel : 'Pay Hours',
				}, {
					xtype : 'customnumberfield',
					hideTrigger : true,
					maxLength : 2,
					name:'payHours'
				}, {
					xtype : 'customnumberfield',
					hideTrigger : true,
					maxLength : 2,
					name:'payHours'
				}, {
					xtype : 'customnumberfield',
					hideTrigger : true,
					maxLength : 2,
					name:'payHours'
				}, {
					xtype : 'customnumberfield',
					hideTrigger : true,
					maxLength : 2,
					name:'payHours'
				} ]
			}
			]
		},
		/* end of fourth row */
		{
			xtype : 'container',
			layout : 'hbox',
			padding : '5 5 0 0',
			items : [ {
				xtype : 'displayfield',
				labelWidth : 100,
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
		}
		]
	}

	]

});