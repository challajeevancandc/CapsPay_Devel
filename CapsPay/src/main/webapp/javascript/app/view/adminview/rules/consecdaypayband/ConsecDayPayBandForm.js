/**
 * Consec Day Pay Band form view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.rules.consecdaypayband.ConsecDayPayBandForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : [ 'CapsPay.view.common.CustomForm' ],
	xtype : 'rules-consecdaypaybandform',
	bodyPadding : '10 10 10 10',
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
	items : [

	{
		xtype : 'form',
		border : false,
		reference : 'consecdaypaybandform',
		items : [ {
			xtype : 'customtextfield',
			fieldLabel : 'Incr Name',
			style : 'width:60% !important',
			labelWidth : 100,
			name : 'payBandName'
		}, {
			xtype : 'customtextarea',
			fieldLabel : 'Description',
			style : 'width:60% !important',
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
				value : new Date(),
				format : 'm/d/Y',
				padding : '0 0 0 0',
				name : 'effectiveDate'
			}, {
				xtype : 'combo',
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
			defaults : {
				padding : '5 0 0 10'
			},
			layout : {
				type : 'column',
				pack : 'start'
			},
			items : [ {
				columnWidth : .04,
				maxWidth : 100,
				padding : '5 0 0 0',
				xtype : 'label',
				text : 'Band'
			}, {
				xtype : 'tbspacer',
				width : 55
			}, {
				columnWidth : .09,
				maxWidth : 90,
				xtype : 'label',
				text : 'Repeat Count'
			}, {
				columnWidth : .10,
				maxWidth : 110,
				xtype : 'label',
				text : 'Elapsed Hours'
			}, {
				columnWidth : .09,
				maxWidth : 90,
				
				xtype : 'label',
				text : 'Pay Code'
			}, {
				columnWidth : .09,
				maxWidth : 90,
				padding : '5 0 0 12',
				xtype : 'label',
				text : 'Pay Rate Src'
			}, {
				columnWidth : .09,
				maxWidth : 90,
				padding : '5 0 0 12',
				xtype : 'label',
				text : 'Pay Hours'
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
				columnWidth : .04,
				maxWidth : 100,
				padding : '5 0 0 0',
				xtype : 'displayfield',
				labelWidth : 10,
				fieldLabel : '1'
			}, {
				xtype : 'textfield',
				hidden:true,
				value:'1',
				name:'bandNum'
			},{
				xtype : 'tbspacer',
				width : 55
			}, {
				//columnWidth : .07,
				columnWidth : .09,
				maxWidth : 90,
				xtype : 'numberfield',
				hideTrigger : true,
				allowDecimals : false,
				name:'bandRepeatCount'
			}, {
				//columnWidth : .07,
				columnWidth : .10,
				maxWidth : 100,
				xtype : 'customnumberfield',
				decimalPrecision : 2,
				hideTrigger : true,
				name:'elapsedHrs'
			}, {
				columnWidth : .09,
				maxWidth : 90,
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
				columnWidth : .09,
				maxWidth : 90,
				xtype : 'combo',
				valueField : 'value',
				displayField : 'value',
				queryMode : 'local',
				bind : {
					store : '{payRateSrcList}'
				},
				name : 'payRateSrc'
			}, {
				columnWidth : .09,
				maxWidth : 90,
				xtype : 'customnumberfield',
				decimalPrecision : 2,
				hideTrigger : true,
				name:'payHours'
			} ]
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
				columnWidth : .04,
				maxWidth : 100,
				padding : '5 0 0 0',
				xtype : 'displayfield',
				labelWidth : 10,
				fieldLabel : '2'
			}, {
				xtype : 'textfield',
				hidden:true,
				value:'2',
				name:'bandNum'
			},{
				xtype : 'tbspacer',
				width : 55
			}, {
				columnWidth : .09,
				maxWidth : 90,
				xtype : 'numberfield',
				allowDecimals : false,
				hideTrigger : true,
				name:'bandRepeatCount'
			}, {
				columnWidth : .10,
				maxWidth : 100,
				xtype : 'customnumberfield',
				decimalPrecision : 2,
				name:'elapsedHrs'
			}, {
				columnWidth : .09,
				maxWidth : 90,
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
				columnWidth : .09,
				maxWidth : 90,
				xtype : 'combo',
				valueField : 'value',
				displayField : 'value',
				queryMode : 'local',
				bind : {
					store : '{payRateSrcList}'
				},
				name : 'payRateSrc'
			}, {
				columnWidth : .09,
				maxWidth : 90,
				xtype : 'customnumberfield',
				decimalPrecision : 2,
				name:'payHours'
			} ]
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
				columnWidth : .04,
				maxWidth : 100,
				padding : '5 0 0 0',
				xtype : 'displayfield',
				labelWidth : 10,
				fieldLabel : '3'
			}, {
				xtype : 'textfield',
				hidden:true,
				value:'3',
				name:'bandNum'
			},{
				xtype : 'tbspacer',
				width : 55
			}, {
				columnWidth : .09,
				maxWidth : 90,
				xtype : 'numberfield',
				allowDecimals : false,
				hideTrigger : true,
				name:'bandRepeatCount'
			}, {
				columnWidth : .10,
				maxWidth : 100,
				xtype : 'customnumberfield',
				decimalPrecision : 2,
				name:'elapsedHrs'
			}, {
				columnWidth : .09,
				maxWidth : 90,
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
				columnWidth : .09,
				maxWidth : 90,
				xtype : 'combo',
				valueField : 'value',
				displayField : 'value',
				queryMode : 'local',
				bind : {
					store : '{payRateSrcList}'
				},
				name : 'payRateSrc'
			}, {
				columnWidth : .09,
				maxWidth : 90,
				xtype : 'customnumberfield',
				decimalPrecision : 2,
				name:'payHours'
			} ]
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
				columnWidth : .04,
				maxWidth : 100,
				padding : '5 0 0 0',
				xtype : 'displayfield',
				labelWidth : 10,
				fieldLabel : '4'
			}, {
				xtype : 'textfield',
				hidden:true,
				value:'4',
				name:'bandNum'
			},{
				xtype : 'tbspacer',
				width : 55
			}, {
				columnWidth : .09,
				maxWidth : 90,
				xtype : 'numberfield',
				allowDecimals : false,
				hideTrigger : true,
				name:'bandRepeatCount'
			}, {
				columnWidth : .10,
				maxWidth : 100,
				xtype : 'customnumberfield',
				decimalPrecision : 2,
				hideTrigger : true,
				name:'elapsedHrs'
			}, {
				columnWidth : .09,
				maxWidth : 90,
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
				columnWidth : .09,
				maxWidth : 90,
				xtype : 'combo',
				valueField : 'value',
				displayField : 'value',
				queryMode : 'local',
				bind : {
					store : '{payRateSrcList}'
				},
				name : 'payRateSrc'
			}, {
				columnWidth : .09,
				maxWidth : 90,
				xtype : 'customnumberfield',
				decimalPrecision : 2,
				name:'payHours'
			} ]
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