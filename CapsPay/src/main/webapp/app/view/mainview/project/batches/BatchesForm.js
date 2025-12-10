/**
 * This is Batches
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.project.batches.BatchesForm', {
	extend : 'Ext.form.Panel',
	requires : ['Ext.form.Panel', 'Ext.button.Button', 'CapsPay.view.common.CustomTextField', 'Ext.grid.plugin.RowEditing','Ext.form.field.Time'],
	xtype : 'project-batchesform',
	autoScroll : true,
	bodyPadding : '5 10 5 10',
	fieldDefaults : {
		labelSeparator : '',
		anchor : '100%'
	},
	dockedItems : [{
		xtype : 'toolbar',
		dock : 'top',
		// enableOverflow : true,
		defaults : {
			xtype : 'button'
		},
		items : [{
			text : 'Clear',
			handler : 'onClearBtnClick',
			reference : 'tbClearBtn'
		}, {
			text : 'Save',
			handler : 'onSaveValidateForm',
			iconCls : 'save-icon',
			reference : 'tbSaveBtn'
		}, {
			text : 'Delete',
			handler : 'onDeleteBtnClick',
			iconCls : 'delete-icon',
			reference : 'tbDeleteBtn'
		}, {
			xtype : 'tbseparator',
			reference : 'tbDeleteBtnSep'
		}, {
			text : 'Notes',
			iconCls : 'note-icon',
			handler : 'onNotesBtnClick',
			reference : 'tbNotesBtn'
		}, {
			text : 'Work Batch',
			iconCls : 'timecards-icon',
			handler : 'onWorkBatchBtnClick',
			reference : 'tbWorkBatchBtn'
		}, {
			xtype : 'tbseparator',
			reference : 'workBatchBtnSep'
		}, {
			text : 'Copy TimeCards',
			handler : 'onCopyTimeCardsBtnClick',
			reference : 'tbCopyTimeCardsBtn'
		}, {
			xtype : 'tbseparator',
			reference : 'copyTimeCardsBtnSep'
		}, {
			text : 'Copy to diff. Projects',
			handler : 'onCopyToDiffProjectsBtnClick',
			reference : 'tbCopyToDiffProjectsBtn'
		}, {
			xtype : 'tbseparator',
			reference : 'copyToDiffProjectsBtnSep'
		}, {
			text : 'Upload To FMS',
			handler : 'onUploadToFMSBtnClick',
			itemId : 'isUploadToFMSBtn',
			reference : 'tbUploadToFMSBtn'
		}, {
			xtype : 'tbseparator',
			reference : 'uploadToFMSBtnSep'
		}, {
			text : 'Refresh List',
			iconCls : 'refresh-icon',
			handler : 'onRefreshBtnClick',
			reference : 'refreshBtn'
		},{
			text : 'Batch Default',
			handler : 'onBatchesDefaultBtnClick',
			reference : 'batchesDefaultBtn',
			defaults : {
				disabled : true
			}
		}, {
			xtype : 'tbseparator',
			reference : 'refreshBtnSep'
		}]
	}],
	defaults : {
		xtype : 'customtextfield',
		layout : 'anchor',
		labelWidth : 130
	},
	items : [
	/* hidden field value is used to save the form */
	{
		xtype : 'form',
		border : false,
		reference : 'batchesForm1',
		items : [
		/*
		 * { xtype : 'customtextfield', fieldLabel : 'Batch Id', anchor : '40%', maxLength : 15, hidden : true, name : 'batchId' },
		 */
		{
			xtype : 'customtextfield',
			fieldLabel : 'isEtcBatch',
			hidden : true,
			name : 'isEtcBatch'
		},
		{
			xtype : 'customtextfield',
			fieldLabel : 'source',
			hidden : true,
			name : 'source'
		},
		{
			xtype : 'customtextfield',
			fieldLabel : 'UpdateCount',
			hidden : true,
			name : 'updateCount'
		},
		{
			xtype : 'customtextfield',
			fieldLabel : 'isDueDateNull',
			hidden : true,
			name : 'isDueDateNull'
		},
		/* end */
		{
			xtype : 'fieldcontainer',
			anchor : '100%',
			layout : 'hbox',
			items : [{
				xtype : 'displayfield',
				fieldLabel : 'Batch Number',
				labelWidth : 130,
				width : '35%',
				cls : 'displayfieldCls',
				maxWidth : 240,
				reference : 'batchNumber',
				name : 'batchId'
			}, {
				xtype : 'displayfield',
				fieldLabel : 'Batch Status',
				labelWidth : 90,
				margin : '0 0 0 10',
				width : '35%',
				maxWidth : 200,
				value : 'Open',
				cls : 'displayfieldCls',
				reference : 'batchStatus',
				name : 'batchStatus'
			},{
				xtype : 'displayfield',
				fieldLabel : 'Invoice Number',
				labelWidth : 90,
				margin : '0 0 0 10',
				width : '35%',
				maxWidth : 200,
				cls : 'displayfieldCls',
				reference : 'invoiceNum',
				name : 'invoiceNum'
			}, {
				xtype : 'displayfield',
				fieldLabel : 'payrollInput Id',
				labelWidth : 90,
				hidden : true,
				margin : '0 0 0 10',
				width : '35%',
				maxWidth : 200,
				cls : 'displayfieldCls',
				reference : 'payrollInputId',
				name : 'payrollInputId'
			}, {
				xtype : 'label',
				text : '',
				reference : 'txtNoteMessage',
				labelWidth : 90,
				margin : '0 0 0 10',
				width : '35%',
				maxWidth : 200
			}]
		},
		{
			xtype : 'fieldcontainer',
			anchor : '100%',
			layout : 'hbox',
			items : [{
				xtype : 'customtextarea',
				fieldLabel : 'Batch Description',
				allowBlank : false,
				labelWidth : 130,
				width : '55%',
				maxWidth : 600,
				maxLength : 255,
				name : 'batchDescription'
			}, {
				xtype: 'combo',
				selectOnFocus: true,
				forceSelection: true,
				fieldLabel: 'Payroll Source',
				labelWidth: 90,
				width: '30%',
				maxWidth: 240,
				margin: '0 0 0 10',
				bind: {
					store: '{payrollSourceComboList}'
				},
				listConfig: {
					minWidth: 210
				},
				valueField: 'payrollSourceId',
				displayField: 'payrollSource',
				queryMode: 'local',
				reference: 'payrollSourceCmb',
				name: 'payrollSourceId',
				listeners: {
					afterRender: 'afterPayrollSourceCmbRender',

					collapse: function (combo) {
						// Clear filter so full list returns on next open
						combo.getStore().clearFilter();
					},

					beforequery: function (queryEvent) {
						var combo = queryEvent.combo;
						var store = combo.getStore();
						// var currentValue = combo.getValue();
						store.clearFilter(true);
						store.filterBy(function (record) {
							// Ensure current value stays visible even if inactive
							// if (currentValue != null && record.get(combo.valueField) === currentValue) {
							// 	return true;
							// }
							// Show only active and not hidden
							return record.get('isActive') === 1;
						});
					}
				}
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				forceSelection : true,
				fieldLabel : 'Arrival Method',
				labelWidth : 90,
				width : '30%',
				maxWidth : 240,
				margin : '0 0 0 10',
				bind : {
					store : '{arrivalMethodComboList}'
				},
				listConfig : {
					minWidth : 210
				},
				valueField : 'arrivalMethodId',
				displayField : 'arrivalMethod',
				queryMode : 'local',
				reference : 'arrivalMethodCmb',
				name : 'arrivalMethodId',
				listeners: {
					blur: function(cb) {
						if (!cb.getValue()) {
							cb.setValue(null);
						}
					},
					collapse: function (combo) {
						combo.getStore().clearFilter();
					},

					beforequery: function (queryEvent) {
						var combo = queryEvent.combo;
						var store = combo.getStore();
						store.clearFilter(true);
						store.filterBy(function (record) {
							return record.get('isActive') === 1;
						});
					}
				}
			}]
		},
		{
			xtype : 'fieldcontainer',
			anchor : '100%',
			layout : 'hbox',
			items : [{
				xtype : 'datefield',
				fieldLabel : 'Work Start Date',
				allowBlank : false,
				labelWidth : 130,
				width : '35%',
				maxWidth : 240,
				format : Helper.getDefaultDateFormat(),
				reference : 'txtWorkStartDate',
				name : 'workStartDate',
				listeners : {
					change : 'onWorkStartDateChange'
				}
			}, {
				xtype : 'datefield',
				fieldLabel : 'Arrival Date',
				labelWidth : 70,
				margin : '0 0 0 5',
				width : '20%',
				maxWidth : 200,
				reference : 'txtArrivalDate',
				format : Helper.getDefaultDateFormat(),
				name : 'arrivalDate',
				listeners : {
					change : 'onArrivalDateChange'
				}
			}, {
				xtype: 'customtextfield',
				fieldLabel : 'Arrival Time',
				labelWidth : 70,
				margin : '0 0 0 5',
				width : '20%',
				maxWidth : 120,
				format : 'H:i',
				reference : 'txtArrivalTime',
				name : 'arrivalTime',
				listeners: {
					keyup: function(field, e) {
						var val = field.getValue().replace(/\D/g, ''); // Remove all non-digit characters
						if (val.length >= 3) {
							val = val.substring(0, 2) + ':' + val.substring(2, 4);
						}
						field.setValue(val);
					},
					change: 'onArrivalDateChange'
				}
			}, {
				xtype : 'datefield',
				fieldLabel : 'Due Date',
				labelWidth : 70,
				margin : '0 0 0 10',
				width : '30%',
				maxWidth : 180,
				format : Helper.getDefaultDateFormat(),
				reference : 'txtDueDate',
				name : 'dueDate'
			}, {
				xtype : 'datefield',
				fieldLabel : 'Check Print Date',
				labelWidth : 90,
				margin : '0 0 0 30',
				width : '30%',
				maxWidth : 200,
				format : 'Y-m-d',
				disabledDays:  [0, 6],
				reference : 'txtcheckPrintDate',
				name : 'checkPrintDate',
				listeners: {
					select : 'onCheckPrintDateUpdated',
					afterrender:'onCheckPrintDateAfterRender',
				}
			}, {
				xtype : 'datefield',
				fieldLabel : 'Client Req Deposit Date',
				labelWidth : 90,
				margin : '0 0 0 30',
				width : '30%',
				maxWidth : 200,
				format : 'Y-m-d',
				reference : 'txtClientRequstedCheckDate',
				name : 'clientReqCheckPrintedDate',
				listeners: {
					keyup: function(field, e) {
						var val = field.getValue().replace(/\D/g, ''); // Remove all non-digit characters
						if (val.length >= 3) {
							val = val.substring(0, 2) + ':' + val.substring(2, 4);
						}
						field.setValue(val);
					},
					afterrender:'onClientReqDateAfterRender',
					select: 'onClientRequestedDateChange'
				}
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'Location',
				labelWidth : 60,
				margin : '0 0 0 15',
				width : 200,
				valueField : 'projectLocationId',
				displayField : 'locationCode',
				queryMode : 'local',
				forceSelection : true,
				listConfig : {
					minWidth : 150
				},
				bind : {
					store : '{projectLocationComboList}'
				},
				reference : 'locationCmbExternal',
				name : 'projectLocationId' // locationId
			}]
		}, {
			xtype : 'fieldcontainer',
			anchor : '100%',
			layout : 'hbox',
			items : [{
				xtype : 'checkbox',
				fieldLabel : 'Do Not Display Check(s)',
				labelWidth : 90,
				maxWidth : 145,
				inputValue : 1,
				uncheckedValue : 0,
				reference : 'isDoNotDisplayChecks',
				name : 'isDoNotDisplayChecks',
				listeners : {
					change : 'onDisplaychecks'
				}
			}, {
				xtype : 'checkbox',
				margin : '0 0 0 30',
				fieldLabel : 'Live Checks Only',
				labelWidth : 120,
				maxWidth : 125,
				inputValue : 1,
				uncheckedValue : 0,
				reference : 'liveChecksOnly',
				name : 'liveChecksOnly'
			}, {
				xtype : 'datefield',
				fieldLabel : 'Submitted Date and Time',
				labelWidth : 90,
				margin : '0 0 0 30',
				width : '30%',
				maxWidth : 280,
				format : 'Y-m-d H:i:s',
				disabled : true,
				reference : 'txtSubmittedDate',
				name : 'submittedDate'
			}, {
				xtype : 'displayfield',
				fieldLabel : 'Created',
				labelWidth : 60,
				margin : '0 0 0 15',
				width : '20%',
				maxWidth : 130,
				reference : 'payDate',
				name : 'payDate'
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				labelClsExtra : 'timecardCls',
				valueField : 'payFrequencyId',
				displayField : 'payFrequencyValue',
				labelWidth : 90,
				width : '30%',
				maxWidth : 240,
				margin : '0 0 0 30',
				queryMode : 'local',
				fieldLabel : 'Tax Frequency',
				reference : 'taxFrequencyCombo',
				listConfig : {
					minWidth : 210
				},
				name : 'taxFrequency',
				bind : {
					store : '{taxFrequencyComboList}'
				},
				listeners : {
					select : 'onTaxFrequencysSelect'
				}
			},
			{
				xtype: 'segmentedbutton',
				reference: 'batchTimeFormatToggle',
				name: 'isStandardTime',
				allowDepress: false,
				margin : '0 0 0 10',
				style: 'margin-top:5px;',
				defaults: {
					cls: 'seg-btn-toggle seg-btn-inactive'
				},
				items: [
					{
						text: 'Military Decimals',
						value: 0,
						pressed: true,
						cls: 'seg-btn-toggle seg-btn-active'
					},
					{
						text: 'Military Minutes',
						value: 1,
						cls: 'seg-btn-toggle seg-btn-inactive'
					}
				],
				listeners: {
					toggle: function(segBtn) {
						segBtn.items.each(function(item) {
							if (item.pressed) {
								item.addCls('seg-btn-active');
								item.removeCls('seg-btn-inactive');
							} else {
								item.addCls('seg-btn-inactive');
								item.removeCls('seg-btn-active');
							}
						});
					}
				}
			}]
		},
			/*{
				xtype : 'fieldcontainer',
				anchor : '100%',
				layout : 'hbox',
				items : [{
					xtype : 'checkbox',
					labelWidth : 120,
					maxWidth : 145,
					inputValue : 1,
					uncheckedValue : 0,
					fieldLabel : '111 LINE PRODUCER OT APPROVED',
					name : 'is111LineProducerOtApproved',
					reference : 'is111LineProducerOtApproved',
					listeners : {
						change : 'onDisplaychecks'
					}
				}, {
					xtype : 'checkbox',
					margin : '0 0 0 30',
					maxWidth : 125,
					inputValue : 1,
					uncheckedValue : 0,
					fieldLabel : '111 MP APPROVED',
					name : 'is111MpApproved',
					labelWidth : 110,
					reference : 'is111MpApproved',
				}]
			}, */
			{
			xtype : 'fieldcontainer',
			anchor : '100%',
			layout : 'hbox',
			items : [{
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'Shoot Days',
				labelWidth : 130,
				width : '40%',
				maxWidth : 200,
				bind : {
					store : '{shootDaysComboList}'
				},
				valueField : 'shootDays',
				displayField : 'shootDays',
				queryMode : 'local',
				reference : 'shootDaysCmb',
				listeners : {
					select : 'onShootDaysSelect'
				}
			}, {
				xtype : 'displayfield',
				fieldLabel : 'blank',
				labelWidth : 130,
				width : '40%',
				maxWidth : 200,
				hidden : true,
				cls : 'displayfieldCls',
				reference : 'displayShootDays',
				labelStyle : 'visibility:hidden;'
			}, {
				xtype : 'tbspacer',
				width : 40
			}, {
				xtype : 'checkbox',
				fieldLabel : 'Pay Premium Overtime',
				labelWidth : 160,
				margin : '0 0 0 10',
				inputValue : 1,
				uncheckedValue : 0,
				reference : 'payPremiumOvertimeCb',
				name : 'isAllowPremiumOT'
			}, {
				xtype : 'displayfield',
				fieldLabel : '(Note: this can be overridden on individual timecards)',
				reference : 'dspNote',
				labelWidth : 300,
				margin : '0 0 0 30'
			}, {
				xtype : 'datefield',
				fieldLabel : 'ECAD',
				labelWidth : 73,
				margin : '0 0 0 110',
				width : '30%',
				maxWidth : 185,
				format : Helper.getDefaultDateFormat(),
				reference : 'eCAD',
				name : 'eCAD'
			}]
		}]
	},

	// batchDafaultForm
	{
		xtype : 'form',
		border : false,
		reference : 'batchDefaultForm',
		items : [{
			xtype : 'fieldcontainer',
			reference : 'shootDaysGrid',
			// flex: 1,
			items : [{
				xtype : 'grid',
				reference : 'batchDefaultListGrid',
				// width : 382,
				height : 250,
				border : true,
				autoScroll : true,
				plugins : [{
					ptype : 'cellediting',
					clicksToEdit : 1,
					autoCancel : false,
					pluginId : 'rowediting',
					listeners : {
						beforeedit : 'onGridEditorBeforeEdit',
						canceledit : 'onGridEditorCancelEdit',
						edit : 'onGridEditorEdit'
					}
				}],
				bind : {
					store : '{batchDefaultListStore}'
				},
				columns : [{
					text : 'Idbatch Default',
					dataIndex : '',
					flex : 1,
					hidden : true
				}, {
					text : 'Batch Id',
					dataIndex : 'batchId',
					flex : 1,
					hidden : true
				}, {
					text : 'UpdateCount',
					dataIndex : 'updateCount',
					flex : 1,
					hidden : true
				}, {
					text : 'Shoot Date',
					dataIndex : 'shootDate',
					reference : 'shootDateCol',
					flex : 1,
					editor : {
						xtype : 'datefield',
						submitFormat : 'm/d/Y - D',
						format : 'm/d/Y',
						minValue : '01/01/2010',
						reference : 'shootDatefield',
						name : 'shootDate'
					}
				}, {
					text : 'Work Zone',
					dataIndex : 'workZone',
					reference : 'workZoneCol',
					flex : 1,
					editor : {
						xtype : 'combo',
						typeAhead : true,
						triggerAction : 'all',
						valueField : 'workZone',
						displayField : 'workZoneDescription',
						queryMode : 'local',
						listConfig : {
							minWidth : 200
						},
						bind : {
							store : '{workZoneComboList}'
						},
						queryMode : 'local',
						forceSelection : true,
						name : 'workZone'
					}
				}, {
					text : 'General Crew Call',
					dataIndex : 'crewCallTime',
					reference : 'crewCallTimeCol',
					renderer : Ext.util.Format.numberRenderer('0.00'),
					flex : 1,
					editor : {
						xtype : 'customnumberfield',
						decimalPrecision : 2,
						maxValue : 99,
						name : 'crewCallTime'
					}
				}, {
					xtype : 'checkcolumn',
					text : 'Ndb',
					reference : 'isNdbFlagCol',
					dataIndex : 'isNdbFlag',
					flex : 1
				}, {
					xtype : 'checkcolumn',
					text : 'Walking Meal',
					reference : 'isWalkingMealCol',
					dataIndex : 'isWalkingMeal',
					flex : 1
				}, {
					xtype : 'checkcolumn',
					text : 'Grace Meal1',
					reference : 'isGraceMeal1Col',
					dataIndex : 'isGraceMeal1',
					flex : 1
				}, {
					xtype : 'checkcolumn',
					text : 'Grace Meal2',
					reference : 'isGraceMeal2Col',
					dataIndex : 'isGraceMeal2',
					flex : 1
				}, {
					xtype : 'checkcolumn',
					text : 'Grace Wrap',
					reference : 'isGraceWrapCol',
					dataIndex : 'isGraceWrap',
					flex : 1
				}, {
					text : 'Time In',
					reference : 'timeInCol',
					dataIndex : 'timeIn',
					renderer : Ext.util.Format.numberRenderer('0.00'),
					hidden : true,
					flex : 1,
					editor : {
						xtype : 'customnumberfield',
						decimalPrecision : 2,
						maxValue : 99,
						name : 'timeIn'
					}
				}, {
					text : 'Meal Out',
					reference : 'timeM1OutCol',
					dataIndex : 'timeM1Out',
					renderer : Ext.util.Format.numberRenderer('0.00'),
					hidden : true,
					flex : 1,
					editor : {
						xtype : 'customnumberfield',
						decimalPrecision : 2,
						maxValue : 99,
						name : 'timeM1Out'
					}
				}, {
					text : 'Meal In',
					reference : 'timeM1InCol',
					dataIndex : 'timeM1In',
					renderer : Ext.util.Format.numberRenderer('0.00'),
					hidden : true,
					flex : 1,
					editor : {
						xtype : 'customnumberfield',
						decimalPrecision : 2,
						maxValue : 99,
						name : 'timeM1In'
					}
				}, {
					text : 'Time Out',
					reference : 'timeOutCol',
					dataIndex : 'timeOut',
					renderer : Ext.util.Format.numberRenderer('0.00'),
					hidden : true,
					flex : 1,
					editor : {
						xtype : 'customnumberfield',
						decimalPrecision : 2,
						maxValue : 99,
						name : 'timeOut'
					}
				}, {
					text : 'Work Location',
					dataIndex : 'projectLocationId',
					reference : 'workLocationCol',
					flex : 1,
					renderer : 'workLocationRenderer',
					editor : {
						xtype : 'combo',
						typeAhead : true,
						triggerAction : 'all',
						valueField : 'projectLocationId',
						displayField : 'locationCode',
						queryMode : 'local',
						listConfig : {
							minWidth : 200
						},
						bind : {
							store : '{workLocationComboList}'
						},
						queryMode : 'local',
						name : 'projectLocationId'
					}
				}, {
					text : 'Tk1 Val',
					reference : 'tk1ValueCol',
					dataIndex : 'tk1Value',
					hidden : true,
					flex : 1,
					editor : {
						xtype : 'customtextfield',
						name : 'tk1Value'
					}
				}, {
					text : 'Tk2 Val',
					dataIndex : 'tk2Value',
					hidden : true,
					flex : 1,
					editor : {
						xtype : 'customtextfield',
						name : 'tk2Value'
					}
				}, {
					text : 'Tk3 Val',
					dataIndex : 'tk3Value',
					hidden : true,
					flex : 1,
					editor : {
						xtype : 'customtextfield',
						name : 'tk3Value'
					}
				}, {
					text : 'Tk4 Val',
					dataIndex : 'tk4Value',
					hidden : true,
					flex : 1,
					editor : {
						xtype : 'customtextfield',
						name : 'tk4Value'
					}
				}, {
					text : 'Tk5 Val',
					dataIndex : 'tk5Value',
					hidden : true,
					flex : 1,
					editor : {
						xtype : 'customtextfield',
						name : 'tk5Value'
					}
				}, {
					text : 'Tk6 Val',
					dataIndex : 'tk6Value',
					hidden : true,
					flex : 1,
					editor : {
						xtype : 'customtextfield',
						name : 'tk6Value'
					}
				}, {
					text : 'Tk7 Val',
					dataIndex : 'tk7Value',
					hidden : true,
					flex : 1,
					editor : {
						xtype : 'customtextfield',
						name : 'tk7Value'
					}
				}, {
					text : 'Tk8 Val',
					dataIndex : 'tk8Value',
					hidden : true,
					flex : 1,
					editor : {
						xtype : 'customtextfield',
						name : 'tk8Value'
					}
				}, {
					text : 'Tk9 Val',
					dataIndex : 'tk9Value',
					hidden : true,
					flex : 1,
					editor : {
						xtype : 'customtextfield',
						name : 'tk9Value'
					}
				}, {
					text : 'Tk10 Val',
					dataIndex : 'tk10Value',
					hidden : true,
					flex : 1,
					editor : {
						xtype : 'customtextfield',
						name : 'tk10Value'
					}
				}, {
					text : '',
					dataIndex : '',
					// hidden : true,
					flex : 1
				}]
			}]
		}]
	}, {
		xtype : 'box',
		hidden : false,
		reference : 'horizontalLine',
		autoEl : {
			tag : 'hr'
		}
	},

	// batchesForm2
	{
		xtype : 'form',
		border : false,
		reference : 'batchesForm2',
		items : [{
			xtype : 'fieldcontainer',
			reference : 'formBatch2',
			items : [{
				xtype : 'fieldcontainer',
				anchor : '100%',
				layout : 'hbox',
				items : [{
					xtype : 'combo',
					selectOnFocus : true,
					fieldLabel : 'Location',
					labelWidth : 120,
					width : 290,
					valueField : 'projectLocationId',
					displayField : 'locationCode',
					queryMode : 'local',
					forceSelection : true,
					listConfig : {
						minWidth : 150
					},
					bind : {
						store : '{projectLocationComboList}'
					},
					reference : 'locationCmb',
					name : 'projectLocationId' // locationId
				}, {
					xtype : 'combo',
					selectOnFocus : true,
					fieldLabel : 'Processing Office',
					labelWidth : 120,
					margin : '0 0 0 10',
					width : 290,
					valueField : 'officeId',
					displayField : 'processCenterName',
					queryMode : 'local',
					forceSelection : true,
					listConfig : {
						minWidth : 150
					},
					bind : {
						store : '{officeComboList}'
					},
					reference : 'processingOfficeCmb',
					name : 'officeId'
				}, {
					xtype : 'combo',
					selectOnFocus : true,
					fieldLabel : 'Office for Invoice',
					labelWidth : 120,
					margin : '0 0 0 10',
					width : 290,
					valueField : 'officeId',
					displayField : 'processCenterName',
					queryMode : 'local',
					forceSelection : true,
					listConfig : {
						minWidth : 150
					},
					bind : {
						store : '{officeComboListByVirtual}'
					},
					reference : 'officeInvoiceCmb',
					name : 'officeInvoiceId'
				},{
					xtype : 'checkbox',
					fieldLabel : 'Check per Timecard',
					inputValue : 1,
					uncheckedValue : 0,
					flex : 1,
					checked : true,
					labelWidth : 120,
					width : 290,
					margin : '0 0 0 10',
					name : 'isPaySheetPerTimecard',
					reference : 'isPaySheetPerTimecard'
				}]
			}, {
				xtype : 'fieldcontainer',
				anchor : '100%',
				layout : 'hbox',
				items : [{
					xtype : 'combo',
					selectOnFocus : true,
					fieldLabel : 'Batch Type',
					labelWidth : 120,
					width : 290,
					valueField : 'batchType',
					displayField : 'batchTypeDesc',
					queryMode : 'local',
					forceSelection : true,
					listConfig : {
						minWidth : 150
					},
					bind : {
						store : '{batchTypeList}'
					},
					value : 'Crew',
					reference : 'BatchTypeCmb',
					name : 'batchType',
					listeners : {
						select : 'onSelectBatchType'
					}
				}, {
					xtype : 'combo',
					selectOnFocus : true,
					fieldLabel : 'Project Special Rule',
					labelWidth : 120,
					margin : '0 0 0 10',
					width : 290,
					valueField : 'lookupId',
					displayField : 'value',
					queryMode : 'local',
					// forceSelection : true,
					listConfig : {
						minWidth : 200
					},
					bind : {
						store : '{specialRuleComboList}'
					},
					reference : 'projectSpecialRuleIdCmb',
					name : 'projectSpecialRuleId'
				},{
					xtype : 'combo',
					fieldLabel : 'Report Group',
					selectOnFocus : true,
					labelWidth : 120,
					margin : '0 0 0 10',
					width : '100%',
					allowBlank : false,
					maxWidth : 290,
					valueField : 'reportGroupId',
					displayField : 'reportGroupCode',
					queryMode : 'local',
					bind : {
						store : '{reportGroupComboList}'
					},
					reference : 'reportGroupCmb',
					name : 'reportGroupId'
				}]
			}, {
				xtype : 'fieldcontainer',
				anchor : '100%',
				layout : 'hbox',
				defaults : {
					xtype : 'checkbox',
					inputValue : 1,
					uncheckedValue : 0
				},
				items : [{
					fieldLabel : 'Waive MP',
					labelWidth : 120,
					width : 230,
					hidden : true,
					reference : 'isWaiveMpCb',
					name : 'isWaiveMp'
				}, {
					xtype : 'displayfield',
					fieldLabel : 'blank',
					labelWidth : 120,
					width : 230,
					cls : 'displayfieldCls',
					reference : 'isWaiveDisplayField',
					labelStyle : 'visibility:hidden;'
				}, {
					fieldLabel : 'Ignore Premium OT',
					labelWidth : 100,
					margin : '0 0 0 10',
					width : 210,
					reference : 'isIgnorePremiumOTCb',
					name : 'isIgnorePremiumOT'
				}, {
					fieldLabel : "Ignore Producer's Week",
					labelWidth : 150,
					margin : '0 0 0 10',
					width : 210,
					reference : 'isIgnoreProducersWeekCb',
					name : 'isIgnoreProducersWeek'
				}, {
					xtype : 'combo',
					selectOnFocus : true,
					fieldLabel : 'Work Zone',
					labelWidth : 100,
					margin : '0 0 0 10',
					width : 210,
					valueField : 'workZone',
					displayField : 'workZoneDescription',
					queryMode : 'local',
					forceSelection : true,
					listConfig : {
						minWidth : 200
					},
					bind : {
						store : '{workZoneComboList}'
					},
					reference : 'defaultWorkZoneCmb',
					name : 'defaultWorkZone'
				}]
			}, {
				xtype : 'fieldcontainer',
				anchor : '100%',
				layout : 'hbox',
				defaults : {
					xtype : 'checkbox',
					inputValue : 1,
					uncheckedValue : 0
				},
				items : [{
					fieldLabel : 'Use French Hours',
					labelWidth : 120,
					width : 230,
					reference : 'isUseFrenchHoursCb',
					name : 'isUseFrenchHours',
					listeners : {
						change : 'onUseFrenchHoursChecked'
					}
				}, {
					fieldLabel : 'Allow Walking Meals',
					labelWidth : 100,
					margin : '0 0 0 10',
					width : 210,
					reference : 'isAllowWalkingMealsCb',
					name : 'isAllowWalkingMeals'
				}, {
					fieldLabel : 'Travel at OT Prem Rate',
					labelWidth : 150,
					margin : '0 0 0 10',
					width : 210,
					disabled : true,
					reference : 'isTravelAtOTPremRateCb',
					name : 'isTravelAtOTPremRate'
				}, {
					fieldLabel : 'Default On-Prod',
					labelWidth : 100,
					margin : '0 0 0 10',
					width : 210,
					reference : 'isDefaultOnProdCb',
					name : 'isDefaultOnProd'
				}]
			}, {
				xtype : 'fieldcontainer',
				anchor : '100%',
				layout : 'hbox',
				items : [{
					xtype : 'datefield',
					fieldLabel : 'Fr. Hours Day 1',
					labelWidth : 120,
					width : 230,
					format : Helper.getDefaultDateFormat(),
					reference : 'txtFrenchHoursDay1',
					name : 'frenchHoursDay1'
				}, {
					xtype : 'datefield',
					fieldLabel : 'Fr. Hours Day 2',
					labelWidth : 100,
					margin : '0 0 0 10',
					width : 210,
					format : Helper.getDefaultDateFormat(),
					reference : 'txtFrenchHoursDay2',
					name : 'frenchHoursDay2'
				}, {
					xtype : 'datefield',
					fieldLabel : 'Fr. Hours Day 3',
					labelWidth : 100,
					margin : '0 0 0 10',
					width : 210,
					format : Helper.getDefaultDateFormat(),
					reference : 'txtFrenchHoursDay3',
					name : 'frenchHoursDay3'
				}, {
					xtype : 'datefield',
					fieldLabel : 'Fr. Hours Day 4',
					labelWidth : 100,
					margin : '0 0 0 10',
					width : 210,
					format : Helper.getDefaultDateFormat(),
					reference : 'txtFrenchHoursDay4',
					name : 'frenchHoursDay4'
				}]
			}, {
				xtype : 'fieldcontainer',
				anchor : '100%',
				layout : 'hbox',
				items : [{
					xtype : 'datefield',
					fieldLabel : 'Fr. Hours Day 5',
					labelWidth : 120,
					width : 230,
					format : Helper.getDefaultDateFormat(),
					reference : 'txtFrenchHoursDay5',
					name : 'frenchHoursDay5'
				}, {
					xtype : 'datefield',
					fieldLabel : 'Fr. Hours Day 6',
					labelWidth : 100,
					margin : '0 0 0 10',
					width : 210,
					format : Helper.getDefaultDateFormat(),
					reference : 'txtFrenchHoursDay6',
					name : 'frenchHoursDay6'
				}, {
					xtype : 'datefield',
					fieldLabel : 'Fr. Hours Day 7',
					labelWidth : 100,
					margin : '0 0 0 10',
					width : 210,
					format : Helper.getDefaultDateFormat(),
					reference : 'txtFrenchHoursDay7',
					name : 'frenchHoursDay7'
				}, {
					xtype : 'checkbox',
					fieldLabel : 'CFWT Exempt',
					labelWidth : 100,
					margin : '0 0 0 10',
					width : 210,
					inputValue : 1,
					uncheckedValue : 0,
					reference : 'cbIsCfwtExempt',
					name : 'isCfwtExempt'
				}]
			}, {
				xtype : 'fieldcontainer',
				anchor : '100%',
				layout : 'hbox',
				defaults : {
					xtype : 'checkbox',
					inputValue : 1,
					uncheckedValue : 0
				},
				items : [{
					fieldLabel : 'Suppress Regular Pay',
					labelWidth : 120,
					width : 230,
					reference : 'isSuppressRegPayCb',
					name : 'isSuppressRegPay'
				}, {
					fieldLabel : 'Internal Use Only',
					labelWidth : 100,
					margin : '0 0 0 10',
					width : 210,
					reference : 'isInternalUseCb',
					name : 'isInternalUse'
				}, {
					xtype : 'customtextfield',
					fieldLabel : 'Check Memo',
					labelWidth : 100,
					margin : '0 0 0 10',
					width : 430,
					reference : 'txtcheckMemo',
					name : 'checkMemo'
				}]
			}, {
				xtype : 'fieldcontainer',
				anchor : '100%',
				layout : 'hbox',
				items : [{
					xtype : 'combo',
					selectOnFocus : true,
					fieldLabel : 'Client/Production Job Number',
					labelWidth : 120,
					width : 410,
					valueField : 'clientProductionJobNumberId',
					displayField : 'productionJobNumberDescription',
					queryMode : 'local',
					// forceSelection : true,
					bind : {
						store : '{clientProdJobNumberComboList}'
					},
					reference : 'clientProductionJobNumberCmb',
					name : 'clientProductionJobNumberId'
				}, {
					xtype : 'tbspacer',
					width : 40
				}, {
					xtype : 'customtextfield',
					fieldLabel : 'Signatory Number',
					labelWidth : 100,
					margin : '0 0 0 10',
					width : 190,
					reference : 'txtSignatoryNumber',
					name : 'signatoryNumber'
				}, {
					xtype : 'button',
					iconCls : 'magnifier-icon',
					tooltip : 'Find Signatory',
					cls : 'searchButton',
					listeners : {
						click : 'onFindSignatoryBtnClick'
					}
				}, {
					xtype : 'customtextfield',
					fieldLabel : 'Check Period Text (optional)',
					labelWidth : 100,
					margin : '0 0 0 10',
					width : 210,
					name : 'checkPayPeriodOverride'
				}]
			}]
		}]
	},

	{
		xtype : 'container',
		layout : 'hbox',
		padding : '5 5 0 0',
		items : [{
			xtype : 'displayfield',
			fieldLabel : 'Last updated By',
			labelWidth : 120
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
	}, {
		xtype : 'container',
		layout : 'hbox',
		padding : '5 5 0 0',
		items : [{
			xtype : 'displayfield',
			fieldLabel : 'Created By',
			labelWidth : 120
		}, {
			xtype : 'displayfield',
			name : 'createdBy'
		}]
	}]
});