/**
 * Project - ProjectBatchFees form view .
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.project.projectbatchfees.ProjectBatchFeesForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : [ 'CapsPay.view.common.CustomForm' ],
	xtype : 'project-projectbatchfeesform',
	bodyPadding : '20 10 20 10',
	autoScroll : true,
	layout : {
		type : 'anchor',
		align : 'stretch',
		pack : 'start'
	},
	defaults : {
//		labelWidth : 150,
		anchor : '100%'
	},
	items : [
	/* hidden field is used to save the form */
	{
		xtype : 'customtextfield',
		fieldLabel : 'idprojectBatchFee',
		hidden : true,
		name : 'id'
	}, {
		xtype : 'customtextfield',
		fieldLabel : 'UpdateCount',
		hidden : true,
		name : 'updateCount'
	},
	/* eof the hidden field */
	{
		xtype : 'container',
		layout : 'column',
		items : [ {
			columnWidth : 0.5,
			maxWidth:600,
			xtype : 'container',
			layout:'vbox',
			items : [ {
				xtype : 'container',
				width : '100%',
				layout : {
					type:'hbox',
					pack:'start'
				},
				items : [ {
					xtype : 'combo',
					selectOnFocus : true,
					fieldLabel : 'Fee Type',
					reference : 'feeTypeCmb',
					bind : {
						store : '{feeTypeList}'
					},
					//maxWidth : 400,
					flex:1,
					//width:'60%',
					labelWidth : 120,
					allowBlank : false,
					forceSelection : true,
					valueField : 'id',
					displayField : 'type',
					queryMode : 'local',
					name : 'type'
				}, {
					xtype : 'customnumberfield',
					fieldLabel : 'Rate',
					margin:'0 0 0 10',
					labelWidth:50,
					//width:'40%',
					maxWidth : 150,
					decimalPrecision : 4,
					name : 'rate',
					maxValue : 9999999,
					maxLength : 16
				} ]
			}, {
				xtype : 'checkbox',
				fieldLabel : 'Flat Fee for Batch',
				width:'90%',
				labelWidth : 120,
				inputValue : 1,
				uncheckedValue : 0,
				name : 'isFlatFeeForBatch'
			}, {
				xtype : 'checkbox',
				fieldLabel : 'Default',
				width:'90%',
				labelWidth : 120,
				checked:true,
				inputValue : 1,
				uncheckedValue : 0,
				name : 'isDefault'
			}, {
				xtype : 'fieldcontainer',
				width:'100%',
				layout :{
					type:'hbox',
 				    align : 'stretch',
					pack:'start'
				},
//				anchor : '100%',
//				padding : '5 5 0 0',
				defaults:{
					labelAlign:'top',
					labelSeparator:'',
					width:'20%',
					hidden : false
				},
				
				items : [ {
					xtype : 'customtextfield',
					fieldLabel : 'Tk1 Val',
					maxWidth : 150,
					maxLength : 20,
					name : ''
				},{
					xtype : 'customtextfield',
					fieldLabel : 'Tk2 Val',
					maxWidth : 150,
					maxLength : 20,
					margin : '0 0 0 5',
					name : ''
				},{
					xtype : 'customtextfield',
					fieldLabel : 'Tk3 Val',
					maxWidth : 150,
					maxLength : 20,
					margin : '0 0 0 5',
					name : ''
				},{
					xtype : 'customtextfield',
					fieldLabel : 'Tk4 Val',
					maxWidth : 150,
					maxLength : 20,
					margin : '0 0 0 5',
					name : ''
				},{
					xtype : 'customtextfield',
					fieldLabel : 'Tk5 Val',
					maxWidth : 150,
					maxLength : 20,
					margin : '0 0 0 5',
					flex:1,
					name : ''
				} ]
			},
			{
				xtype : 'fieldcontainer',
				width:'100%',
				layout :{
					type:'hbox',
 				    align : 'stretch',
					pack:'start'
				},
//				anchor : '100%',
//				padding : '5 5 0 0',
				defaults:{
					labelAlign:'top',
					labelSeparator:'',
					width:'20%',
					hidden : false
				},
				
				items : [ {
					xtype : 'customtextfield',
					fieldLabel : 'Tk6 Val',
					maxWidth : 150,
					maxLength : 20,
					name : ''
				},{
					xtype : 'customtextfield',
					fieldLabel : 'Tk7 Val',
					maxWidth : 150,
					maxLength : 20,
					margin : '0 0 0 5',
					name : ''
				},{
					xtype : 'customtextfield',
					fieldLabel : 'Tk8 Val',
					maxWidth : 150,
					maxLength : 20,
					margin : '0 0 0 5',
					name : ''
				},{
					xtype : 'customtextfield',
					fieldLabel : 'Tk9 Val',
					maxWidth : 150,
					maxLength : 20,
					margin : '0 0 0 5',
					name : ''
				},{
					xtype : 'customtextfield',
					fieldLabel : 'Tk10 Val',
					maxWidth : 150,
					maxLength : 20,
					margin : '0 0 0 5',
					flex:1,
					name : ''
				} ]
			}
			]

		}, {
			columnWidth : 0.5,
			maxWidth:600,
			xtype : 'container',
			margin:'0 10 0 10',
			layout : 'column',
			items : [ {
				columnWidth : 0.4,
				xtype : 'container',
				defaults : {
					labelSeparator : '',
					labelWidth:220
				},
				items : [ {
					xtype : 'displayfield',
					fieldLabel : 'Blank',
					labelStyle : 'visibility:hidden;'
				},  {
					xtype : 'displayfield',
					fieldLabel : 'Blank',
					labelStyle : 'visibility:hidden;'
				},  {
					xtype : 'displayfield',
					fieldLabel : 'Blank',
					labelStyle : 'visibility:hidden;'
				}, {
					xtype : 'displayfield',
					fieldLabel : 'Person Batch Amt'
				}, {
					xtype : 'displayfield',
					fieldLabel : 'Person Day Batch Amt'
				}, {
					xtype : 'displayfield',
					fieldLabel : 'Person Period Batch Amt'
				}, {
					xtype : 'displayfield',
					fieldLabel : 'Total Batch Amt'
				} ]
			}, {
				columnWidth : 0.3,
				xtype : 'container',
				defaults : {
					labelSeparator : ''
				},
				items : [  {
					xtype : 'displayfield',
					fieldLabel : 'Blank',
					labelStyle : 'visibility:hidden;'
				},  {
					xtype : 'displayfield',
					fieldLabel : 'Blank',
					labelStyle : 'visibility:hidden;'
				}, {
					xtype : 'displayfield',
					fieldLabel : 'Min',
				}, {
					xtype : 'displayfield',
					name : 'minPersonInvoiceAmt'
				}, {
					xtype : 'displayfield',
					name : 'minPersonDayInvoiceAmt'
				}, {
					xtype : 'displayfield',
					name : 'minPersonPeriodInvoiceAmt'
				}, {
					xtype : 'displayfield'
				} ]
			}, {
				columnWidth : 0.3,
				xtype : 'container',
				defaults : {
					labelSeparator : '',
					labelWidth:130
				},
				items : [ {
					xtype : 'displayfield',
					fieldLabel : 'Blank',
					labelStyle : 'visibility:hidden;'
				},  {
					xtype : 'displayfield',
					fieldLabel : 'Blank',
					labelStyle : 'visibility:hidden;'
				},  {
					xtype : 'displayfield',
					fieldLabel : 'Cap',
				}, {
					xtype : 'displayfield',
					name : 'capPersonInvoiceAmt'
				}, {
					xtype : 'displayfield',
					name : 'capPersonDayInvoiceAmt'
				}, {
					xtype : 'displayfield',
					name : 'capPersonPeriodInvoiceAmt'
				}, {
					xtype : 'displayfield',
					name : 'capTotalInvoiceAmt'
				} ]
			} ]
		} ]
	}, {
		xtype : 'container',
		layout : 'hbox',
		padding : '5 5 0 0',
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
	} ]

});