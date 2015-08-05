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
	items : [

	{
		xtype : 'form',
		border : false,
		reference : 'consecdaypaybandform',
		items : [ {
			xtype : 'customtextfield',
			fieldLabel : 'Inor Name',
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
				width : '15%',
				padding : '0 0 0 0',
				name : 'effectiveDate'
			}, {
				xtype : 'combo',
				width : '15%',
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
				padding : '5 0 0 0',
				xtype : 'label',
				text : 'Band'
			}, {
				xtype : 'tbspacer',
				width : 55
			}, {
				columnWidth : .07,
				xtype : 'label',
				text : 'Repeat Count'
			}, {
				columnWidth : .07,
				xtype : 'label',
				text : 'Elapsed Hours'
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
				padding : '5 0 0 0',
				xtype : 'label',
				text : '1'
			}, {
				xtype : 'textfield',
				hidden:true,
				value:'1',
				name:'bandNum'
			},{
				xtype : 'tbspacer',
				width : 55
			}, {
				columnWidth : .07,
				xtype : 'numberfield',
				hideTrigger : true,
				name:'bandRepeatCount'
			}, {
				columnWidth : .07,
				xtype : 'numberfield',
				hideTrigger : true,
				name:'elapsedHrs'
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
				padding : '5 0 0 0',
				xtype : 'label',
				text : '2'
			}, {
				xtype : 'textfield',
				hidden:true,
				value:'2',
				name:'bandNum'
			},{
				xtype : 'tbspacer',
				width : 55
			}, {
				columnWidth : .07,
				xtype : 'numberfield',
				hideTrigger : true,
				name:'bandRepeatCount'
			}, {
				columnWidth : .07,
				xtype : 'numberfield',
				hideTrigger : true,
				name:'elapsedHrs'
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
				padding : '5 0 0 0',
				xtype : 'label',
				text : '3'
			}, {
				xtype : 'textfield',
				hidden:true,
				value:'3',
				name:'bandNum'
			},{
				xtype : 'tbspacer',
				width : 55
			}, {
				columnWidth : .07,
				xtype : 'numberfield',
				hideTrigger : true,
				name:'bandRepeatCount'
			}, {
				columnWidth : .07,
				xtype : 'numberfield',
				hideTrigger : true,
				name:'elapsedHrs'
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
				padding : '5 0 0 0',
				xtype : 'label',
				text : '4'
			}, {
				xtype : 'textfield',
				hidden:true,
				value:'4',
				name:'bandNum'
			},{
				xtype : 'tbspacer',
				width : 55
			}, {
				columnWidth : .07,
				xtype : 'numberfield',
				hideTrigger : true,
				name:'bandRepeatCount'
			}, {
				columnWidth : .07,
				xtype : 'numberfield',
				hideTrigger : true,
				name:'elapsedHrs'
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
				name:'payHours'
			} ]
		},
		/* end of fourth row */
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
	}

	]

});