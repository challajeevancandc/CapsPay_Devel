/**
 * Lookup Employee window view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.batch.timecards.hourtimecard.Deduction', {
	extend : 'Ext.window.Window',
	requires : [ 'Ext.window.Window', 
	             'Ext.container.Container',
	             'Ext.grid.filters.Filters',
	             'CapsPay.view.mainview.batch.timecards.hourtimecard.DeductionModel',
	             'CapsPay.view.mainview.batch.timecards.hourtimecard.DeductionController',
	             'CapsPay.view.common.CustomForm' ,
	             ],
    viewModel : {
    	 type : 'timecard-deduction-viewmodel'
     },
    controller : 'timecard-deduction-viewctrl',
    
	gridReference : 'deductionWindowGrid',
	formReference : 'deductionWindowForm',
	layout : 'border',
	//modal : true,
	autoShow : true,
	closable : true,
	width : 950,
	height : 600,
	title : 'TimeCard Deductions',
	items : [ {
		region : 'center',
		xtype : 'grid',
		// this model name property is used to add column level filter based
		// upon model data type
		reference : 'deductionWindowGrid',
		flex : 1,
		autoScroll : true,
		//title : 'TimeCard Deductions',
		columns : [ {
			xtype : 'rownumberer',
			resizable : true,
			width : 40
		}, {
			text : 'Timecard Deduction Id',
			hidden : true,
			minWidth : 100,
			dataIndex : 'timecardDeductionId'
		}, {
			text : 'Timecard Header Id',
			hidden : true,
			minWidth : 100,
			dataIndex : 'timecardHeaderId'
		}, {
			text : 'Deduction Type Id',
			hidden : true,
			minWidth : 100,
			dataIndex : 'deductionTypeId'
		}, {
			text : 'EOR Employee Deduction Id',
			hidden : true,
			minWidth : 100,
			dataIndex : 'eorEmployeeDeductionId'
		}, {
			text : 'Contract Union Deduction Id',
			hidden : true,
			minWidth : 100,
			dataIndex : 'contractUnionDeductionId'
		}, {
			text : 'Batch Deduction Id',
			hidden : true,
			minWidth : 100,
			dataIndex : 'batchDeductionId'
		}, {
			text : 'Vendor Id',
			hidden : true,
			minWidth : 100,
			dataIndex : 'vendorId'
		}, {
			text : 'Date',
			hidden : true,
			minWidth : 100,
			dataIndex : 'deductionDate'
		}, {
			text : 'Deduction Type',
			hidden : true,
			minWidth : 100,
			dataIndex : 'deductionType'
		}, {
			text : 'Description',
			minWidth : 200,
			flex : 1,
			dataIndex : 'description'
		}, {
			text : 'Calc On',
			minWidth : 100,
			flex : 1,
			dataIndex : 'calculatedOn',
			renderer : function(value, metaData, record) {
				var calculatedOn = record.get('calculatedOn');
				return (calculatedOn== null || Ext.isEmpty(calculatedOn)) ? "" : record.get('calculatedOnDescription');
			}
		}, {
			text : 'Calc By',
			minWidth : 100,
			flex : 1,
			dataIndex : 'calculatedBy',
			renderer : function(value, metaData, record) {
				var calculatedBy = record.get('calculatedBy');
				return (calculatedBy== null || Ext.isEmpty(calculatedBy)) ? "" : record.get('calculatedByDescription');
			}
		}, {
			text : 'Calc Rate',
			minWidth : 100,
			flex : 1,
			dataIndex : 'calculatedRate'
		}, {
			text : 'Calculated Om',
			minWidth : 100,
			flex : 1,
			dataIndex : 'calculateOn'
		}, {
			text : 'Amount',
			minWidth : 100,
			flex : 1,
			dataIndex : 'amount'
		}, {
			text : 'Note',
			hidden : true,
			minWidth : 100,
			dataIndex : 'note'
		}, {
			text : '1 Time',
			hidden : true,
			minWidth : 100,
			dataIndex : 'isOneTimeDeduction'
		}, {
			text : 'Billable',
			hidden : true,
			minWidth : 100,
			dataIndex : 'isBillableDeduction'
		}, {
			text : 'Not Taken',
			hidden : true,
			minWidth : 100,
			dataIndex : 'isNotTaken'
		}, {
			text : 'Pre Tax',
			hidden : true,
			minWidth : 40,
			dataIndex : 'preTax'
		}, {
			text : 'Priority',
			minWidth : 100,
			dataIndex : 'priority'
		}, {
			text : 'Bank Account',
			hidden : true,
			minWidth : 100,
			dataIndex : 'bankAccount'
		}, {
			text : 'Bank Route',
			hidden : true,
			minWidth : 100,
			dataIndex : 'bankRoute'
		}, {
			text : 'UpdateCount',
			hidden : true,
			minWidth : 100,
			dataIndex : 'updateCount'
		}, {
			text : 'TK1 Val',
			minWidth : 100,
			hidden : true,
			dataIndex : 'tk1Value'
		}, {
			text : 'TK2 Val',
			minWidth : 100,
			hidden : true,
			dataIndex : 'tk2Value'
		}, {
			text : 'TK3 Val',
			minWidth : 100,
			hidden : true,
			dataIndex : 'tk3Value'
		}, {
			text : 'TK4 Val',
			minWidth : 100,
			hidden : true,
			dataIndex : 'tk4Value'
		}, {
			text : 'TK5 Val',
			minWidth : 100,
			hidden : true,
			dataIndex : 'tk5Value'
		}, {
			text : 'TK6 Val',
			minWidth : 100,
			hidden : true,
			dataIndex : 'tk6Value'
		}, {
			text : 'TK7 Val',
			minWidth : 100,
			hidden : true,
			dataIndex : 'tk7Value'
		}, {
			text : 'TK8 Val',
			minWidth : 100,
			hidden : true,
			dataIndex : 'tk8Value'
		}, {
			text : 'TK9 Val',
			minWidth : 100,
			hidden : true,
			dataIndex : 'tk9Value'
		}, {
			text : 'TK10 Val',
			minWidth : 100,
			hidden : true,
			dataIndex : 'tk10Value'
		}, {
			text : 'Client Prod Job Number Id',
			minWidth : 100,
			hidden : true,
			dataIndex : 'clientProdJobNumberId'
		}, {
			text : 'BatchType',
			minWidth : 100,
			hidden : true,
			dataIndex : 'batchType'
		}],
		bind : {
			store : '{timecardDeductionList}'
		},
		flex : 1
	}, {
		xtype : 'form',
		//id : 'expenseCSS',
		region : 'south',
		url : '',
		flex : 2,
		maxHeight : 500,
		scrollable : true,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		isCopyBtn : false,
		reference : 'timecardDeductionWindowForm',
		layout : 'anchor',
		bodyPadding : 5,
		tbar : [{
			xtype : 'button',
			text : 'Clear',
			handler : 'onClearBtnClick'
		},{
			xtype : 'button',
			text : 'Save',
			handler : 'onSaveBtnClick'
		},{
			xtype : 'button',
			text : 'Delete',
			handler : 'onDeleteBtnClick'
		},{
			xtype : 'button',
			text : 'Refresh List',
			handler : 'onRefreshListBtnClick'
		},
		{
			xtype : 'button',
			text : 'Close',
			handler : 'onCloseBtnClick'
		}],
		items : [{
			xtype : 'fieldcontainer',
			anchor : '100%',
			layout : 'hbox',
			defaults : {
				labelSeparator : '',
//				labelAlign : 'top',
				margin : '0 0 0 0'
			},
			items : [ {
				xtype : 'combo',
				selectOnFocus : true,
				labelWidth : 120,
				valueField : 'id',
				displayField : 'value',
				queryMode : 'local',
				fieldLabel : 'Type',
				width : '35%',
				maxWidth : 250,
				name : 'deductionTypeId',
				bind : {
					store : '{deductionTypeComboList}'
				}
			}, {
				xtype : 'displayfield',
				fieldLabel : 'Description',
				margin : '0 0 0 10',
				width : '15%',
				maxWidth : 100,
				reference : 'dspDescription',
				name : 'description'
			}]
		},{
			xtype : 'fieldcontainer',
			anchor : '100%',
			layout : 'hbox',
			defaults : {
				labelSeparator : '',
//				labelAlign : 'top',
				margin : '0 0 0 0'
			},
			items : [ {
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'Calculate On',
				valueField : 'id',
				displayField : 'value',
				queryMode : 'local',
				width : '35%',
				maxWidth : 250,
				name : 'calculatedOn',
				labelWidth : 120,
				bind : {
					store : '{calculatedOnComboList}'
				}
			}, {
				xtype : 'combo',
				fieldLabel : 'Calculate By',
				valueField : 'id',
				displayField : 'value',
				queryMode : 'local',
				margin : '0 0 0 10',
				width : '25%',
				maxWidth : 200,
				labelWidth : 80,
				name : 'calculatedBy',
				bind : {
					store : '{calculatedByComboList}'
				}
			}, {
				xtype : 'customnumberfield',
				fieldLabel : 'Rate',
				margin : '0 0 0 10',
				width : '25%',
				maxWidth : 120,
				labelWidth : 50,
				decimalPrecision : 6,
				maxLength : 14,
				name : 'rate'
			}, {
				xtype : 'customnumberfield',
				fieldLabel : 'Calculated On',
				margin : '0 0 0 10',
				decimalPrecision : 6,
				width : '25%',
				maxWidth : 150,
				labelWidth : 80,
				maxValue : 999999999,
				maxLength : 14,
				value : '0.00'
			} ,{
				xtype : 'customnumberfield',
				fieldLabel : 'Amount',
				margin : '0 0 0 10',
				decimalPrecision : 2,
				width : '25%',
				maxWidth : 150,
				maxValue : 9999999,
				labelWidth : 50,
				value : '0.00',
				maxLength : 13,
				name : 'amount'
			}]
		},
		{
			xtype : 'fieldcontainer',
			anchor : '100%',
			layout : 'hbox',
			defaults : {
				labelSeparator : '',
//				labelAlign : 'top',
				margin : '0 0 0 0'
			},
			items : [ {
				xtype : 'displayfield',
				fieldLabel : 'Billiable Deduction',
				width : '35%',
				labelWidth : 120,
				maxWidth : 250,
				name : 'billiable'
			}, {
				xtype : 'checkbox',
				fieldLabel : 'Is Not Taken',
				margin : '0 0 0 10',
				width : '25%',
				labelWidth : 80,
				maxWidth : 160,
				name : 'isNotTaken'
			}, {
				xtype : 'checkbox',
				fieldLabel : 'Zero Net Check',
				margin : '0 0 0 10',
				labelWidth : 90,
				width : '25%',
				maxWidth : 120,
				name : 'isZeroNetCheck'
			},{
				xtype : 'combo',
				fieldLabel : 'Client Prod Job Num',
				valueField : 'id',
				displayField : 'value',
				queryMode : 'local',
				margin : '0 0 0 10',
				labelWidth : 120,
				//width : '25%',
				maxWidth : 250,
				name : 'clientProdjobNumber',
				bind : {
					store : '{clientProdJobNumberComboList}'
				}
			}]
		}, 
		{
			xtype : 'fieldset',
			width : 500,
			title : 'Tracking keys',
			layout : 'vbox',
			items : [{
				xtype : 'fieldcontainer',
				layout : 'hbox',
				defaults : {
					labelSeparator : '',
					labelAlign : 'top',
					margin : '0 5 0 0',
					width : 80
				},
				items : [{
					xtype : 'textfield',
					fieldLabel : 'TK1',
					name : 'tk1'
				},{
					xtype : 'textfield',
					fieldLabel : 'TK2',
					name : 'tk2'
				},{
					xtype : 'textfield',
					fieldLabel : 'TK3',
					name : 'tk3'
				},{
					xtype : 'textfield',
					fieldLabel : 'TK4',
					name : 'tk4'
				},{
					xtype : 'textfield',
					fieldLabel : 'TK5',
					name : 'tk5'
				}]
			},{
				xtype : 'fieldcontainer',
				layout : 'hbox',
				defaults : {
					labelSeparator : '',
					labelAlign : 'top',
					margin : '0 5 0 0',
					width : 80
				},
				items : [{
					xtype : 'textfield',
					fieldLabel : 'TK6',
					name : 'tk6'
				},{
					xtype : 'textfield',
					fieldLabel : 'TK7',
					name : 'tk7'
				},{
					xtype : 'textfield',
					fieldLabel : 'TK8',
					name : 'tk8'
				},{
					xtype : 'textfield',
					fieldLabel : 'TK9',
					name : 'tk9'
				},{
					xtype : 'textfield',
					fieldLabel : 'TK10',
					name : 'tk10'
				}]
			}]
		},
		{
			xtype : 'panel',
			margin : '10 0 10 0',
			html : "<b>If expected Deductions are not listed read the following Deductions will only appear when their Effective Date is on or before the Batch Due Date (Invoice Date) In addition EOR Employee Deductions will only appear after the SSN has been mappedAlso, Union Deductions will only appear when they match the Employee's UnionFinally, check the Deduction has not been limited to a Client</b>"
		},
		{
			xtype : 'fieldcontainer',
			//anchor : '100%',
			layout : 'hbox',
			defaults : {
				labelSeparator : '',
				margin : '0 0 0 0'
			},
			items : [ {
				xtype : 'textfield',
				labelWidth : 120,
				fieldLabel : 'Bank Account',
				width : '35%',
				maxWidth : 275,
				name : 'bankAccount'
			}, {
				xtype : 'textfield',
				labelWidth : 120,
				margin : '0 0 0 10',
				fieldLabel : 'Bank Route',
				width : '35%',
				maxWidth : 250,
				name : 'bankRoute'
			}]
		},
		{
			xtype : 'fieldcontainer',
			anchor : '100%',
			layout : 'hbox',
			defaults : {
				labelSeparator : '',
				margin : '0 0 0 0'
			},
			items : [{
			        	 xtype : 'fieldcontainer',
			        	 layout : 'hbox',
			        	 anchor : '35%',
			 			 defaults : {
			 				labelSeparator : '',
			 				margin : '0 0 0 0'
			 			 },
			 			 items : [{
							xtype : 'textfield',
							labelWidth : 120,
							fieldLabel : 'Vendor Number',
							//width : '35%',
							reference : 'txtVendorNumber',
							maxWidth : 250,
							name : 'vendorNumber'
						}, {
							xtype : 'hiddenfield',
							fieldLabel : 'vendorId',
							hidden : true,
							name : 'vendorId',
							reference : 'txtVendorId'	
						}, {
							xtype : 'button',
							iconCls : 'magnifier-icon',
							tooltip : 'Find Vendor',
							listeners : {
								click : 'onFindVendorBtnClick'
							}
						}]
			         }, {
				xtype : 'displayfield',
				labelWidth : 120,
				margin : '0 0 0 10',
				fieldLabel : 'Vendor Name',
				width : '65%',
				maxWidth : 400,
				reference : 'txtVendorName',
				name : 'vendor Name'
			}]
		},
		{
			xtype : 'customtextarea',
			anchor : '100%',
			maxWidth : 535,
			labelWidth : 120,
			fieldLabel : 'Notes',
			name : 'note'
		},
		{
			xtype : 'container',
			layout : 'hbox',
			padding : '5 5 0 0',
			items : [ {
				xtype : 'displayfield',
				labelWidth : 120,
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