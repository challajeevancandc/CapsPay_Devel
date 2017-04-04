/**
 * Main -> EOR - Invoice form view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.mainview.eor.invoicing.AdjustBillingForm', {
	extend : 'Ext.form.Panel',
//	requires : ['CapsPay.view.common.CustomForm'],
	xtype : 'main-eor-invoice-adjustbillingform',
	bodyPadding : '5 0 5 10',
	autoScroll : true,
	layout : {
		type : 'vbox',
		align : 'stretch',
		pack : 'start'
	},
	items : [{
		xtype : 'form',
		border : false,
		reference : 'adjustBillingForm1',
		items : [
		/* hidden field is used to save the form */
		{
			xtype : 'customtextfield',
			fieldLabel : 'timecardBillingId',
			hidden : true,
			name : 'timecardBillingId'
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
			items : [{
				columnWidth : .50,
				maxWidth : 220,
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
				items : [{
					xtype : 'hidden',
					width : 150,
					name : 'lineType',
					reference : 'lineTypeField'
				}, {
					xtype : 'displayfield',
					fieldLabel : 'Line Type',
					fieldCls : 'displayfield-AdjustBilling',
					width : 150,
					name : 'lineTypeDescription'
				// reference : 'lineTypeField'
				}, {
					xtype : 'displayfield',
					fieldLabel : 'Fee Type',
					width : 150,
					fieldCls : 'displayfield-AdjustBilling',
					name : 'feeType',
					reference : 'feeTypeField'
				}, {
					xtype : 'checkbox',
					fieldLabel : 'is Flat',
					width : 150,
					name : 'isFlat',
					inputValue : 1,
					uncheckedValue : 0
				}, {
					xtype : 'customtextfield', //customnumberfield
					fieldLabel : 'Tax Rate',
					width : 150,
					name : 'taxRate',
					reference : 'taxRateField',
					decimalPrecision : 6,
					hideTrigger: true,
					listeners : {
						change : 'onTaxRateChange'
					}
				}, {
					xtype : 'displayfield',
					fieldLabel : 'Amt. Taxable',
					width : 150,
					fieldCls : 'displayfield-AdjustBilling',
					name : 'taxableAmount',
					reference : 'taxableAmountField',
					renderer : Ext.util.Format.numberRenderer('0.00')
				}, {
					xtype : 'displayfield',
					fieldLabel : 'WC Code',
					width : 150,
					fieldCls : 'displayfield-AdjustBilling',
					name : 'wcCode',
					reference : 'wcCodeField'
				}, {
					xtype : 'datefield',
					fieldLabel : 'Work Date',
					// width : '100%',
					// maxWidth : 210,
					maxLength : 10,
					value : Ext.util.Format.date(new Date(), 'm-d-Y'),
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
					}
				}]
			}, {
				columnWidth : .25,
				xtype : 'container',
				margin : '0 0 0 10',
				layout : {
					type : 'vbox',
					align : 'stretch',
					pack : 'start'
				},
				defaults : {
					labelWidth : 100
				},
				items : [{
					xtype : 'displayfield',
					fieldLabel : 'Description',
					width : 150,
					fieldCls : 'displayfield-AdjustBilling',
					name : 'description',
					reference : 'descriptionField'
				}, {
					xtype : 'displayfield',
					fieldLabel : 'Tax Type',
					width : 150,
					fieldCls : 'displayfield-AdjustBilling',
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
					maxWidth : 250,
					bind : {
						store : '{calcByComboList}'
					},
					name : 'calculateBy',
					listeners : {
						select : 'onCalculationChange'
					}
				}, {
					xtype : 'displayfield',
					fieldLabel : 'Job Title',
					width : 150,
					fieldCls : 'displayfield-AdjustBilling',
					name : 'scheduleOccupation',
					reference : 'jobTitleField'
				}, {
					xtype : 'fieldcontainer',
					fieldLabel : 'CPJN',
					reference : 'adjustBillingCPJN',
					disabled : true,
					layout : {
						type : 'hbox',
						pack : 'start',
						align : 'stretch'
					},
					items : [{
						xtype : 'textfield',
						name : 'clientProductionJobNumberId',
						reference : 'txtClientProductionJobNumberId',
						hidden : true,
						flex : 1
					}, {
						xtype : 'textfield',
						name : 'clientProductionJobNumber',
						reference : 'txtclientProductionJobNumber',
						maxWidth : 130,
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
					}]
				}]
			}, {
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
				items : [{/*
							 * xtype : 'displayfield', fieldLabel : 'Line', width : 150, name : 'line', // value : 1, reference : 'lineField'
							 */}, {
					xtype : 'displayfield',
					fieldLabel : 'DeductionType',
					width : 150,
					fieldCls : 'displayfield-AdjustBilling',
					name : 'deductionType',
					reference : 'DeductionTypeField'
				}, {
					xtype : 'customnumberfield',
					fieldLabel : 'Billed On',
					maxWidth : 250,
					// fieldCls : 'displayfield-AdjustBilling',
					name : 'amountBilledOn',
					reference : 'billedOnField',
					decimalPrecision : 2,					
					listeners : {
						change : 'onBilledChange'
					}
				}, {
					xtype : 'displayfield',
					fieldLabel : 'Work Country',
					width : 150,
					fieldCls : 'displayfield-AdjustBilling',
					name : 'country',
					reference : 'workCountryField'
				}]
			},

			{
				columnWidth : .25,
				xtype : 'container',
				// maxWidth : 750,
				// margin : '0 0 0 10',
				layout : {
					type : 'vbox',
					align : 'stretch',
					pack : 'start'
				},
				defaults : {
					labelWidth : 100
				},
				items : [{
					xtype : 'displayfield',
					fieldLabel : 'Fringe Line',
					width : 150,
					fieldCls : 'displayfield-AdjustBilling',
					name : 'fringeType',
					reference : 'fringeLineField'
				}, {
					xtype : 'customtextfield',
					fieldLabel : 'Amount',
					width : 50,
					name : 'amount',
					reference : 'amountField',
					decimalPrecision : 2,					
					listeners : {
						change : 'onAmountValChange'
					}
				}, {
					xtype : 'displayfield',
					fieldLabel : 'Work State',
					width : 150,
					fieldCls : 'displayfield-AdjustBilling',
					name : 'state',
					reference : 'workStateField'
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
	},

	{
		xtype : 'fieldcontainer',
		// flex: 1,
		items : [{
			xtype : 'grid',
			reference : 'adjustBillingNoteGrid',
			modelName : 'CapsPay.model.common.Notes',
			margin : '10 0 0 0',
			// width : '85%',
			height : 100,
			border : true,
			autoScroll : true,
			columns : [{
				text : 'Comment',
				dataIndex : 'note',
				flex : 1,
				minWidth : 350
			}, {
				text : 'By',
				dataIndex : 'userId',
				// flex : 1,
				minWidth : 120
			}, {
				text : 'Date',
				dataIndex : 'updateDatetime',
				// flex : 1,
				minWidth : 120
			}],
			bind : {
				store : '{adjustBillingNoteList}'
			},
			listeners : {
				itemclick : 'adjustBillingNoteSelection'
			}
		}]
	}, {
		xtype : 'form',
		border : false,
		reference : 'adjustBillingNoteForm',
		url : 'noteController/saveOrUpdateNote',
		items : [{
			xtype : 'fieldcontainer',
			margin : '5 0 0 0',
			layout : {
				type : 'hbox',
				pack : 'center'
			},
			items : [{
				xtype : 'button',
				text : 'Add / Update',
				handler : 'onAddUpdateAdujustBillingNoteBtnClick'// onSaveBtnClick
			}, {
				xtype : 'button',
				text : 'Clear',
				margin : '0 0 0 10',
				handler : 'onClearAdjustBillingNoteBtnClick'
			}, {
				xtype : 'button',
				text : 'Delete',
				margin : '0 0 0 10',
				disabled : true,
				reference : 'deleteAdjustBillingNote',
				handler : 'onDeleteAdjustBillingNoteBtnClick'
			}]
		}, {
			xtype : 'hiddenfield',
			fieldLabel : 'Note Id',
			name : 'textId',
			width : '80%'
		}, {
			xtype : 'hiddenfield',
			fieldLabel : 'Update Count',
			name : 'updateCount',
			width : '80%'
		}, {
			xtype : 'customtextarea',
			fieldLabel : 'Note',
			labelAlign : 'top',
			// margin : '5 0 0 0',
			width : '60%',
			height : '20',
			name : 'note',
			reference : 'adjustBillingNote'
		}, {
			xtype : 'container',
			layout : 'hbox',
			padding : '5 5 0 0',
			// anchor : '80%',
			items : [{
				xtype : 'displayfield',
				fieldLabel : 'Updated Userid',
				name : 'userId'
			}, {
				xtype : 'tbspacer',
				width : 90
			}, {
				xtype : 'displayfield',
				fieldLabel : 'Update Date',
				name : 'updateDatetime'
			}]
		}]
	}]
});