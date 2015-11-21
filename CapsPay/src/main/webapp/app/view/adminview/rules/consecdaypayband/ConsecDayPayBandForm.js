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
	items : [
		{
		xtype : 'form',
		border : false,
		reference : 'consecDayPayBandInfoForm',
		items : [ 
			//hidden field is used to save or update the form detail
			{
				xtype : 'hiddenfield',
				name : 'consecutiveDayPayBandId'
			}, {
				xtype : 'hiddenfield',
				name : 'updateCount'
			},
			// end         
		{
			xtype : 'customtextfield',
			fieldLabel : 'Incr Name',
			width : '100%',
			maxWidth : 530,
			labelWidth : 100,
			allowBlank : false,
			reference : 'payBandNameField',
			name : 'payBandName'
		}, {
			xtype : 'customtextarea',
			fieldLabel : 'Description',
			width : '100%',
			maxWidth : 530,
			labelWidth : 100,
			allowBlank : false,
			name : 'description'
		}, {
			xtype : 'checkbox',
			fieldLabel : 'Is Active',
			inputValue : 1,
			uncheckedValue : 0,
			labelWidth : 100,
			name : 'isActive'
		} ]

	}, {
		xtype : 'form',
		border : false,
		reference : 'consecutiveDayPayBandDetailForm',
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
				allowBlank : false,
				width : 100,
				format : Helper.getDefaultDateFormat(),
				padding : '0 0 0 0',
				reference : 'effectiveDate',
				name : 'effectiveDate'
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				width : '15%',
				maxWidth : 150,
				valueField : 'effectiveDate',
				displayField : 'effectiveDate',
				reference : 'effectiveDateList',
				queryMode : 'local',
				bind : {
					store : '{consecDayPayBandEfectiveDateComboList}'
				},
				submitValue : false,
				name : 'effectiveDate',
				listeners : {
					select : 'onEffectiveDateSelect'
				}
			} ]
		},
		/* first row */
		
		{
			xtype : 'container',
			layout :{
				type : 'vbox',
				pack : 'start'
			},
			items : [
			      {
			    	  xtype : 'form',
			    	  border : false,
			    	  reference : 'bandNumber1Form',
			    	  layout : 'hbox',
			    	  defaults : {
			    		  width : 80
			    	  },
			    	  items : [
			    	           {
			    	        	xtype : 'displayfield',
			   					fieldLabel : 'Band',
			   					labelAlign : 'top',
			   					width : 105,
			   					value : '1',
			   					submitValue : true,
			   					name : 'bandNumber'
			    	           },
			    	           {
			    	        	   xtype : 'hiddenfield',
			    	        	   name : 'consecutiveDayPayBandId'
			    	           },
			    	           {
			    	        	   xtype : 'hiddenfield',
			    	        	   name : 'consecutiveDayPayBandDetailId'
			    	           },
			    	           {
			    	        	xtype : 'customnumberfield',
			   					fieldLabel : 'Repeat Count',
			   					labelAlign : 'top',
			   					maxLength : 2,
			   					labelWidth : 100,
			   					minValue : 0,
			   					value : 0,
			   					decimalPrecision: 0,
			   					name:'bandRepeatCount'
			    	           },
			    	           {
			    	        	xtype : 'customnumberfield',
			    	        	margin : '0 0 0 10',
			   					maxValue : 99,
			   					fieldLabel : 'Elapsed Hours',
			   					labelAlign : 'top',
			   					width : 90,
			   					name:'elapsedHours'
			    	           },
			    	           {
			    	        	xtype : 'combo',
			    	        	margin : '0 0 0 10',
			    	        	fieldLabel : 'Pay Code',
			    	        	labelAlign : 'top',
			    	        	labelWidth : 100,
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
			    	           },
			    	           {
			    	        	xtype : 'combo',
			    	        	margin : '0 0 0 10',
			    	        	fieldLabel : 'Pay Rate Src',
			    	        	labelAlign : 'top',
			    	        	labelWidth : 100,
			   					selectOnFocus : true,
			   					valueField : 'value',
			   					displayField : 'value',
			   					queryMode : 'local',
			   					forceSelection : true,
			   					bind : {
			   						store : '{payRateSrcList}'
			   					},
			   					name : 'payRateSrc'
			    	           },
			    	           {
			    	        	xtype : 'customnumberfield',
			    	        	margin : '0 0 0 10',
			    	        	fieldLabel : 'Pay Hours',
			    	        	labelAlign : 'top',
			    	        	width : 60,
			   					maxLength : 9,
			   					name:'payHours'
			    	           }
			    	           ]
			      } ,
			      {
			    	  xtype : 'form',
			    	  border : false,
			    	  reference : 'bandNumber2Form',
			    	  layout : 'hbox',
			    	  defaults : {
			    		  width : 80
			    	  },
			    	  items : [
			    	           {
			    	        	xtype : 'displayfield',
			   					value : '2',
			   					fieldLabel : '',
			   					submitValue : true,
			   					width : 105,
			   					name : 'bandNumber'
			    	           },
			    	           {
			    	        	   xtype : 'hiddenfield',
			    	        	   name : 'consecutiveDayPayBandId'
			    	           },
			    	           {
			    	        	   xtype : 'hiddenfield',
			    	        	   name : 'consecutiveDayPayBandDetailId'
			    	           },
			    	           {
			    	        	xtype : 'customnumberfield',
			    	        	fieldLabel : '',
			   					labelWidth : 100,
			   					hideTrigger : true,
			   					allowDecimals : false,
			   					maxLength : 2,
			   					minValue : 0,
			   					value : 0,
			   					decimalPrecision: 0,
			   					name:'bandRepeatCount'
			    	           },
			    	           {
			    	        	xtype : 'customnumberfield',
			    	        	margin : '0 0 0 10',
			    	        	fieldLabel : '',
			    	        	width : 90,
			   					maxValue : 99,
			   					name:'elapsedHours'
			    	           },
			    	           {
			    	        	xtype : 'combo',
			    	        	margin : '0 0 0 10',
			    	        	fieldLabel : '',
			   					labelWidth : 100,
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
			    	           },
			    	           {
			    	        	xtype : 'combo',
			    	        	margin : '0 0 0 10',
			    	        	fieldLabel : '',
			   					labelWidth : 100,
			   					selectOnFocus : true,
			   					valueField : 'value',
			   					displayField : 'value',
			   					queryMode : 'local',
			   					forceSelection : true,
			   					bind : {
			   						store : '{payRateSrcList}'
			   					},
			   					name : 'payRateSrc'
			    	           },
			    	           {
			    	        	xtype : 'customnumberfield',
			    	        	margin : '0 0 0 10',
			    	        	fieldLabel : '',
			    	        	width : 60,
			   					maxLength : 9,
			   					name:'payHours'
			    	           }
			    	           ]
			      } ,
			      {
			    	  xtype : 'form',
			    	  border : false,
			    	  reference : 'bandNumber3Form',
			    	  layout : 'hbox',
			    	  defaults : {
			    		  width : 80
			    	  },
			    	  items : [
			    	           {
			    	        	xtype : 'displayfield',
			   					value : '3',
			   					fieldLabel : '',
			   					width : 105,
			   					submitValue : true,
			   					name : 'bandNumber'
			    	           },
			    	           {
			    	        	   xtype : 'hiddenfield',
			    	        	   name : 'consecutiveDayPayBandId'
			    	           },
			    	           {
			    	        	   xtype : 'hiddenfield',
			    	        	   name : 'consecutiveDayPayBandDetailId'
			    	           },
			    	           {
			    	        	xtype : 'customnumberfield',
			    	        	fieldLabel : '',
			   					labelWidth : 100,
			   					hideTrigger : true,
			   					allowDecimals : false,
			   					maxLength : 2,
			   					minValue : 0,
			   					value : 0,
			   					decimalPrecision: 0,
			   					name:'bandRepeatCount'
			    	           },
			    	           {
			    	        	xtype : 'customnumberfield',
			    	        	margin : '0 0 0 10',
			    	        	fieldLabel : '',
			    	        	width : 90,
			   					maxValue : 99,
			   					name:'elapsedHours'
			    	           },
			    	           {
			    	        	xtype : 'combo',
			    	        	margin : '0 0 0 10',
			    	        	fieldLabel : '',
			   					labelWidth : 100,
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
			    	           },
			    	           {
			    	        	xtype : 'combo',
			    	        	margin : '0 0 0 10',
			    	        	fieldLabel : '',
			   					labelWidth : 100,
			   					selectOnFocus : true,
			   					valueField : 'value',
			   					displayField : 'value',
			   					queryMode : 'local',
			   					forceSelection : true,
			   					bind : {
			   						store : '{payRateSrcList}'
			   					},
			   					name : 'payRateSrc'
			    	           },
			    	           {
			    	        	xtype : 'customnumberfield',
			    	        	margin : '0 0 0 10',
			    	        	fieldLabel : '',
			    	        	width : 60,
			   					maxLength : 9,
			   					name:'payHours'
			    	           }
			    	           ]
			      } ,
			      {
			    	  xtype : 'form',
			    	  border : false,
			    	  reference : 'bandNumber4Form',
			    	  layout : 'hbox',
			    	  defaults : {
			    		  width : 80
			    	  },
			    	  items : [
			    	           {
			    	        	xtype : 'displayfield',
			   					value : '4',
			   					fieldLabel : '',
			   					submitValue : true,
			   					width : 105,
			   					name : 'bandNumber'
			    	           },
			    	           {
			    	        	   xtype : 'hiddenfield',
			    	        	   name : 'consecutiveDayPayBandId'
			    	           },
			    	           {
			    	        	   xtype : 'hiddenfield',
			    	        	   name : 'consecutiveDayPayBandDetailId'
			    	           },
			    	           {
			    	        	xtype : 'customnumberfield',
			    	        	fieldLabel : '',
			   					labelWidth : 100,
			   					hideTrigger : true,
			   					allowDecimals : false,
			   					minValue : 0,
			   					value : 0,
			   					maxLength : 2,
			   					decimalPrecision: 0,
			   					name:'bandRepeatCount'
			    	           },
			    	           {
			    	        	xtype : 'customnumberfield',
			    	        	margin : '0 0 0 10',
			    	        	fieldLabel : '',
			    	        	width : 90,
			   					maxValue : 99,
			   					name:'elapsedHours'
			    	           },
			    	           {
			    	        	xtype : 'combo',
			    	        	margin : '0 0 0 10',
			    	        	fieldLabel : '',
			   					labelWidth : 100,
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
			    	           },
			    	           {
			    	        	xtype : 'combo',
			    	        	margin : '0 0 0 10',
			    	        	fieldLabel : '',
			   					labelWidth : 100,
			   					selectOnFocus : true,
			   					valueField : 'value',
			   					displayField : 'value',
			   					queryMode : 'local',
			   					forceSelection : true,
			   					bind : {
			   						store : '{payRateSrcList}'
			   					},
			   					name : 'payRateSrc'
			    	           },
			    	           {
			    	        	xtype : 'customnumberfield',
			    	        	margin : '0 0 0 10',
			    	        	fieldLabel : '',
			    	        	width : 60,
			   					maxLength : 9,
			   					name:'payHours'
			    	           }
			    	           ]
			      } 
			      ]
		},

		{
			xtype : 'container',
			layout : 'hbox',
			padding : '5 5 0 0',
			items : [ {
				xtype : 'displayfield',
				submitValue : false,
				labelWidth : 100,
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
		}
		]
	}

	]

});