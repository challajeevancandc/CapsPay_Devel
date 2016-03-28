/**
 * Main -> EOR - Invoice form view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.mainview.eor.invoicing.AdjustBillingForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : [ 'CapsPay.view.common.CustomForm' ],
	xtype : 'main-eor-invoice-adjustbillingform',
	bodyPadding : '5 0 5 10',
	autoScroll : true,
	layout : {
		type : 'vbox',
		align : 'stretch',
		pack : 'start'
	},
	fieldDefaults : {
		labelSeparator : ' : ',
		labelWidth : 140
	},
	items : [
	{
		xtype : 'container',
		layout : 'column',
		items : [ {
			columnWidth : .50,
			maxWidth : 200,
			xtype : 'container',
			layout : {
				type : 'vbox',
				pack : 'start',
				align : 'stretch'
			},
			defaults : {
				labelWidth : 100,
				width : '100%'
			},
			items : [ {
				xtype : 'displayfield',
				fieldLabel : 'Line Type',
				width : 150,
				name : 'lineType',
				reference : 'lineTypeField'
			}, {
				xtype : 'displayfield',
				fieldLabel : 'Fee Type',
				width : 150,
				name : 'feeType',
				reference : 'feeTypeField'
			}, {
				xtype : 'checkbox',
				fieldLabel : 'is Flat',
				width : 150,
				name : 'isFlat'
			}, {
				xtype : 'customnumberfield',
				fieldLabel : 'Tax Rate',
				width : 150,
				name : 'taxRate',
				reference : 'taxRateField'
			}, {
				xtype : 'displayfield',
				fieldLabel : 'Amt. Taxable',
				width : 150,
				name : 'amount',
				reference : 'taxableAmountField',
				renderer:  Ext.util.Format.numberRenderer('0.00')
			}, {
				xtype : 'displayfield',
				fieldLabel : 'WC Code',
				width : 150,
				name : 'wcCode',
				reference : 'wcCodeField'
			}, {
				xtype : 'datefield',
				fieldLabel : 'Work Date',
				//										allowBlank : false,
				width : '100%',
				maxWidth : 210,
				maxLength : 10,
				format : Helper.getDefaultDateFormat(),// 'm/d/Y',
				//										value : new Date(),
				name : 'workDate'
			}, {
				xtype : 'container',
				width : '100%',
				maxWidth : 470,
				layout : {
					type : 'hbox',
					align : 'stretch',
					pack : 'start'
				},
				defaults : {
					width : '50%'
				}/*,
				items : [ {
					xtype : 'displayfield',
					fieldLabel : 'Last updated By',
					labelWidth : 140,
					name : 'updateUserId'
				}, {
					xtype : 'displayfield',
					fieldLabel : '@',
					labelWidth : 20,
					name : 'updateDatetime',
					margin : '0 0 0 20'
				} ]*/
			} ]
		}, {
			columnWidth : .25,
			xtype : 'container',
//			maxWidth : 750,
			margin : '0 0 0 10',
			layout : {
				type : 'vbox',
				align : 'stretch',
				pack : 'start'
			},
			defaults : {
				labelWidth : 100
//				width : '100%'
			},
			items : [ {
				xtype : 'displayfield',
				fieldLabel : 'Description',
				width : 150,
				name : 'description',
				reference : 'descriptionField'
			}, {
				xtype : 'displayfield',
				fieldLabel : 'Tax Type',
				width : 150,
				name : 'taxType',
				reference : 'taxTypeField'
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				queryMode : 'local',
				displayField : 'calculateByDescription',
				valueField : 'calculateBy',
				fieldLabel : 'CalcBy',
				width : '40%',
				maxWidth : 305,
				bind : {
					store : '{calcByComboList}'
				},
				name : 'calculateBy'
			
			/*
				xtype : 'combo',
				fieldLabel : 'CalcBy',
				width : 70,
				name : 'calculateBy',
				bind : {
					store : '{CalcByCombo}'
				},
				reference : 'calculateByCombo'
			*/}, {
				xtype : 'displayfield',
				fieldLabel : 'Job Title',
				width : 150,
				name : 'scheduleOccupation',
				reference : 'jobTitleField'
			}, {
				xtype : 'fieldcontainer',
				fieldLabel : 'CPJN',
				layout : {
					type : 'hbox',
					pack : 'start',
					align : 'stretch'
				},
				items : [ {
					xtype : 'textfield',
					name : 'clientProductionJobNumberId',
					reference : 'txtClientProductionJobNumberId',
					hidden : true,
					flex : 1
				}, {
					xtype : 'textfield',
					name : 'clientProductionJobNumber',
					reference : 'txtclientProductionJobNumber',
					flex : 1,
					listeners : {
						change : 'onclientProductionJobNumberChange',
						specialkey : 'onclientProductionJobNumberEnterClick'
					}
				}, {
					xtype : 'button',
					width : 25,
					iconCls : 'magnifier-icon',
					listeners : {
						click : 'onFindCpjnBtnClick'
					}
				} ]
			} ]
		},{
			columnWidth : .25,
			xtype : 'container',
			maxWidth : 750,
			margin : '0 0 0 10',
			layout : {
				type : 'vbox',
				align : 'stretch',
				pack : 'start'
			},
			defaults : {
				labelWidth : 100,
				width : '100%'
			},
			items : [ {
				xtype : 'displayfield',
				fieldLabel : 'Line',
				width : 150,
				name : 'line',
				reference : 'lineField'
			}, {
				xtype : 'displayfield',
				fieldLabel : 'DeductionType',
				width : 150,
				name : 'DeductionType',
				reference : 'DeductionTypeField'
			}, {
				xtype : 'displayfield',
				fieldLabel : 'Billed On',
				width : 150,
				name : 'amountBilledOn',
				reference : 'billedOnField'
			}, {
				xtype : 'displayfield',
				fieldLabel : 'Work Country',
				width : 150,
				name : 'workCountry',
				reference : 'workCountryField'
			}]
		},
		
		{
			columnWidth : .25,
			xtype : 'container',
			maxWidth : 750,
			margin : '0 0 0 10',
			layout : {
				type : 'vbox',
				align : 'stretch',
				pack : 'start'
			},
			defaults : {
				labelWidth : 100,
				width : '100%'
			},
			items : [ {
				xtype : 'displayfield',
				fieldLabel : 'Fringe Line',
				width : 150,
				name : 'fringeType',
				reference : 'fringeLineField'
			}, {
				xtype : 'textfield',
				fieldLabel : 'Amount',
				width : 150,
				name : 'taxableAmount',
				reference : 'amountField',
				renderer:  Ext.util.Format.numberRenderer('0.00')
			}]
		} ]
	},
	{
		xtype : 'container',
		layout : 'hbox',
		padding : '5 5 0 0',
		items : [ {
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
		} ]
	}]
});