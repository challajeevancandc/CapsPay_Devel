/**
 * This is Batches
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.project.batches.BatchesForm',
{
	extend : 'Ext.form.Panel',
	requires : [ 'Ext.form.Panel', 'Ext.button.Button',
			'CapsPay.view.common.CustomTextField',
			'Ext.grid.plugin.RowEditing' ],
	xtype : 'project-batchesform',
	autoScroll : true,
	bodyPadding : '5 10 5 10',
	fieldDefaults : {
		labelSeparator : '',
		anchor : '100%'
	},
	dockedItems : [ {
		xtype : 'toolbar',
		dock : 'top',
		enableOverflow : true,
		defaults : {
			xtype : 'button'
		},
		items : [ {
			text : 'Clear',
			handler : 'onClearBtnClick',
			reference : 'tbClearBtn'
		}, {
			text : 'Save',
			handler : 'onSaveBtnClick',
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
			reference : 'notesBtn'
		}, {
			text : 'Work Batch',
			iconCls : 'timecards-icon',
			handler : 'onWorkBatchBtnClick',
			reference : 'workBatchBtn'
		}, {
			xtype : 'tbseparator',
			reference : 'workBatchBtnSep'
		}, {
			text : 'Copy TimeCards',
			handler : 'onCopyTimeCardsBtnClick',
			reference : 'copyTimeCardsBtn'
		}, {
			xtype : 'tbseparator',
			reference : 'copyTimeCardsBtnSep'
		}, {
			text : 'Copy to diff. Projects',
			handler : 'onCopyToDiffProjectsBtnClick',
			reference : 'copyToDiffProjectsBtn'
		}, {
			xtype : 'tbseparator',
			reference : 'copyToDiffProjectsBtnSep'
		}, {
			text : 'Refresh List',
			handler : 'onRefreshBtnClick',
			reference : 'refreshBtn'
		} ]
	} ],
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
						{
							fieldLabel : 'Batch Id',
							anchor : '40%',
							maxLength : 15,
							hidden : true,
							name : 'batchId'
						},
						{
							xtype : 'customtextfield',
							fieldLabel : 'UpdateCount',
							hidden : true,
							name : 'updateCount'
						},
						/* end */
						{
							xtype : 'fieldcontainer',
							anchor : '100%',
							layout : 'hbox',
							items : [ {
								xtype : 'displayfield',
								fieldLabel : 'Batch Number',
								labelWidth : 130,
								width : '35%',
								maxWidth : 240,
								name : 'batchId'
							}, {
								xtype : 'displayfield',
								fieldLabel : 'Batch Status',
								labelWidth : 90,
								margin : '0 0 0 10',
								width : '35%',
								maxWidth : 200,
								value : 'Open',
								name : 'batchStatus'
							} ]
						},
						{
							xtype : 'customtextarea',
							fieldLabel : 'Batch Description',
							allowBlank : false,
							anchor : '70%',
							maxWidth : 600,
							maxLength : 255,
							name : 'batchDescription'
						},
						{
							xtype : 'fieldcontainer',
							anchor : '100%',
							layout : 'hbox',
							items : [
									{
										xtype : 'datefield',
										fieldLabel : 'Work Start Date',
										labelWidth : 130,
										width : '35%',
										maxWidth : 240,
										format : Helper.getDefaultDateFormat(),
										reference : 'txtWorkStartDate',
										name : 'workStartDate'
									},
									{
										xtype : 'datefield',
										fieldLabel : 'Due Date',
										labelWidth : 90,
										margin : '0 0 0 10',
										width : '30%',
										maxWidth : 200,
										format : Helper.getDefaultDateFormat(),
										name : 'dueDate'
									}, {
										xtype : 'displayfield',
										fieldLabel : 'Created',
										labelWidth : 60,
										margin : '0 0 0 10',
										// width : '20%',
										// maxWidth : 170,
										name : 'payDate'
									} ]
						},
						{
							xtype : 'fieldcontainer',
							anchor : '100%',
							layout : 'hbox',
							items : [
									{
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
									},
									{
										xtype : 'tbspacer',
										width : 40
									},
									{
										xtype : 'checkbox',
										fieldLabel : 'Pay Premium Overtime',
										labelWidth : 180,
										margin : '0 0 0 10',
										// width : '35%',
										// maxWidth : 200,
										reference : 'payPremiumOvertimeCb',
										name : 'isAllowPremiumOT'
									},
									{
										xtype : 'displayfield',
										fieldLabel : '(Note: this can be overridden on individual timecards)',
										reference : 'dspNote',
										labelWidth : 300,
										margin : '0 0 0 30'
									// width : '25%',
									// maxWidth : 170
									} ]
						} ]
			},
			
			//batchDafaultForm
			{
				xtype : 'form',
				border : false,
				reference : 'batchDefaultForm',
				items : [ {
					xtype : 'fieldcontainer',
					reference : 'shootDaysGrid',
					// flex: 1,
					items : [ {
						xtype : 'grid',
						reference : 'batchDefaultListGrid',
						// width : 382,
						height : 150,
						border : true,
						autoScroll : true,
						plugins : [ {
							ptype : 'rowediting',
							clicksToMoveEditor : 1,
							autoCancel : false,
							pluginId : 'rowediting',
							listeners : {
								beforeedit : 'onGridEditorBeforeEdit',
								canceledit : 'onGridEditorCancelEdit',
								edit : 'onGridEditorEdit'
							}

						} ],
						bind : {
							store : '{batchDefaultListStore}'
						},
						columns : [
								{
									text : 'Idbatch Default',
									dataIndex : '',
									flex : 1,
									hidden : true
								},
								{
									text : 'Batch Id',
									dataIndex : 'batchId',
									flex : 1,
									hidden : true
								},
								{
									text : 'UpdateCount',
									dataIndex : 'updateCount',
									flex : 1,
									hidden : true
								},
								{
									text : 'Shoot Date',
									dataIndex : '',
									flex : 1,
									editor : {
										xtype : 'datefield',
										format : Helper.getDefaultDateFormat(),
										name : ''
									}
								},
								{
									text : 'Work Zone',
									dataIndex : '',
									flex : 1,
									editor : {
										xtype : 'combo',
										typeAhead : true,
										triggerAction : 'all',
										/*
										 * bind : { store :
										 * '{contractUnionScheduleOccupationComboListByScheduleId}' },
										 * listConfig : {
										 * minWidth : 150 },
										 * valueField :
										 * 'occupationCode',
										 * displayField :
										 * 'occupationCode',
										 */
										queryMode : 'local',
										forceSelection : true,
										name : 'occupationCode'
									}
								},
								{
									text : 'General Crew Call',
									dataIndex : '',
									flex : 1,
									editor : {
										xtype : 'customnumberfield',
										decimalPrecision : 2,
										maxValue : 99,
										name : ''
									}
								},
								{
									xtype : 'checkcolumn',
									text : 'Ndb',
									dataIndex : '',
									flex : 1,
									editor : {
										xtype : 'checkbox',
										name : '',
										cls : 'x-grid-checkheader-editor'
									}
								},
								{
									xtype : 'checkcolumn',
									text : 'Working Meal',
									dataIndex : '',
									flex : 1,
									editor : {
										xtype : 'checkbox',
										name : '',
										cls : 'x-grid-checkheader-editor'
									}
								},
								{
									xtype : 'checkcolumn',
									text : 'Grace Meal1',
									dataIndex : '',
									flex : 1,
									editor : {
										xtype : 'checkbox',
										name : '',
										cls : 'x-grid-checkheader-editor'
									}
								},
								{
									xtype : 'checkcolumn',
									text : 'Grace Meal2',
									dataIndex : '',
									flex : 1,
									editor : {
										xtype : 'checkbox',
										name : '',
										cls : 'x-grid-checkheader-editor'
									}
								},
								{
									xtype : 'checkcolumn',
									text : 'Grace Wrap',
									dataIndex : '',
									flex : 1,
									editor : {
										xtype : 'checkbox',
										name : '',
										cls : 'x-grid-checkheader-editor'
									}
								},
								{
									text : 'Time In',
									dataIndex : '',
									hidden : true,
									flex : 1,
									editor : {
										xtype : 'customnumberfield',
										decimalPrecision : 2,
										maxValue : 99,
										name : ''
									}
								},
								{
									text : 'Meal Out',
									dataIndex : '',
									hidden : true,
									flex : 1,
									editor : {
										xtype : 'customnumberfield',
										decimalPrecision : 2,
										maxValue : 99,
										name : ''
									}
								},
								{
									text : 'Meal In',
									dataIndex : '',
									hidden : true,
									flex : 1,
									editor : {
										xtype : 'customnumberfield',
										decimalPrecision : 2,
										maxValue : 99,
										name : ''
									}
								},
								{
									text : 'Time Out',
									dataIndex : '',
									hidden : true,
									flex : 1,
									editor : {
										xtype : 'customnumberfield',
										decimalPrecision : 2,
										maxValue : 99,
										name : ''
									}
								},
								{
									text : 'Tk1 Val',
									dataIndex : '',
									hidden : true,
									flex : 1,
									editor : {
										xtype : 'customtextfield',
										name : ''
									}
								},
								{
									text : 'Tk2 Val',
									dataIndex : '',
									hidden : true,
									flex : 1,
									editor : {
										xtype : 'customtextfield',
										name : ''
									}
								},
								{
									text : 'Tk3 Val',
									dataIndex : '',
									hidden : true,
									flex : 1,
									editor : {
										xtype : 'customtextfield',
										name : ''
									}
								},
								{
									text : 'Tk4 Val',
									dataIndex : '',
									hidden : true,
									flex : 1,
									editor : {
										xtype : 'customtextfield',
										name : ''
									}
								},
								{
									text : 'Tk5 Val',
									dataIndex : '',
									hidden : true,
									flex : 1,
									editor : {
										xtype : 'customtextfield',
										name : ''
									}
								},
								{
									text : 'Tk6 Val',
									dataIndex : '',
									hidden : true,
									flex : 1,
									editor : {
										xtype : 'customtextfield',
										name : ''
									}
								},
								{
									text : 'Tk7 Val',
									dataIndex : '',
									hidden : true,
									flex : 1,
									editor : {
										xtype : 'customtextfield',
										name : ''
									}
								},
								{
									text : 'Tk8 Val',
									dataIndex : '',
									hidden : true,
									flex : 1,
									editor : {
										xtype : 'customtextfield',
										name : ''
									}
								},
								{
									text : 'Tk9 Val',
									dataIndex : '',
									hidden : true,
									flex : 1,
									editor : {
										xtype : 'customtextfield',
										name : ''
									}
								},
								{
									text : 'Tk10 Val',
									dataIndex : '',
									hidden : true,
									flex : 1,
									editor : {
										xtype : 'customtextfield',
										name : ''
									}
								}, {
									text : '',
									dataIndex : '',
									// hidden : true,
									flex : 1
								} ]
					} ]
				} ]
			},
			
			{
				xtype : 'box',
				hidden : false,
				autoEl : {
					tag : 'hr'
				}
			},
			
			//batchesForm2
			{
				xtype : 'form',
				border : false,
				reference : 'batchForm2',
				items : [
						{
							xtype : 'fieldcontainer',
							anchor : '100%',
							layout : 'hbox',
							items : [
									{
										xtype : 'combo',
										selectOnFocus : true,
										fieldLabel : 'Location',
										labelWidth : 120,
										width : '35%',
										maxWidth : 290,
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
									},
									{
										xtype : 'combo',
										fieldLabel : 'Processing Office',
										labelWidth : 120,
										margin : '0 0 0 10',
										width : '35%',
										maxWidth : 290,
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
									},
									{
										xtype : 'combo',
										fieldLabel : 'Office for Invoice',
										labelWidth : 120,
										margin : '0 0 0 10',
										width : '35%',
										maxWidth : 290,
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
									} ]
						},
						{
							xtype : 'fieldcontainer',
							anchor : '100%',
							layout : 'hbox',
							items : [
									{
										xtype : 'combo',
										fieldLabel : 'Batch Type',
										labelWidth : 120,
										width : '35%',
										maxWidth : 290,
										name : 'batchType'
									},
									{
										xtype : 'combo',
										fieldLabel : 'Project Special Rule',
										labelWidth : 120,
										margin : '0 0 0 10',
										width : '35%',
										maxWidth : 290,
										valueField : 'lookupId',
										displayField : 'value',
										queryMode : 'local',
										forceSelection : true,
										listConfig : {
											minWidth : 200
										},
										bind : {
											store : '{specialRuleComboList}'
										},
										name : 'projectSpecialRuleId'
									} ]
						},
						{
							xtype : 'fieldcontainer',
							anchor : '100%',
							layout : 'hbox',
							defaults : {
								xtype : 'checkbox',
								inputValue : 1,
								uncheckedValue : 0
							},
							items : [
									{
										fieldLabel : 'Waive MP',
										labelWidth : 120,
										width : '35%',
										maxWidth : 230,
										hidden : true,
										name : 'isWaiveMp'
									},
									{
										xtype : 'displayfield',
										fieldLabel : 'blank',
										width : '35%',
										labelWidth : 120,
										maxWidth : 230,

										cls : 'displayfieldCls',
										reference : 'hiddendisplay',
										labelStyle : 'visibility:hidden;'
									},
									{
										fieldLabel : 'Ignore Premium OT',
										labelWidth : 150,
										margin : '0 0 0 10',
										width : '30%',
										maxWidth : 210,
										name : 'isIgnorePremiumOT'
									},
									{
										fieldLabel : "Ignore Producer's Week",
										labelWidth : 150,
										margin : '0 0 0 10',
										width : '30%',
										maxWidth : 210,
										name : 'isIgnoreProducersWeek'
									},
									{
										xtype : 'combo',
										fieldLabel : 'Work Zone',
										labelWidth : 100,
										margin : '0 0 0 10',
										width : '30%',
										maxWidth : 210,
										name : 'defaultWorkZone'
									} ]
						},
						{
							xtype : 'fieldcontainer',
							anchor : '100%',
							layout : 'hbox',
							defaults : {
								xtype : 'checkbox',
								inputValue : 1,
								uncheckedValue : 0
							},
							items : [
									{
										fieldLabel : 'Use French Hours',
										labelWidth : 120,
										width : '35%',
										maxWidth : 230,
										name : 'isUseFrenchHours',
										listeners : {
											change : 'onUseFrenchHoursChecked'
										}
									},
									{
										fieldLabel : 'Allow Walking Meals',
										labelWidth : 150,
										margin : '0 0 0 10',
										width : '30%',
										maxWidth : 210,
										name : 'isAllowWalkingMeals'
									},
									{
										fieldLabel : 'Travel at OT Prem Rate',
										labelWidth : 150,
										margin : '0 0 0 10',
										width : '30%',
										maxWidth : 210,
										name : 'isTravelAtOTPremRate'
									},
									{
										fieldLabel : 'Default On-Prod',
										labelWidth : 100,
										margin : '0 0 0 10',
										width : '30%',
										maxWidth : 210,
										name : 'isDefaultOnProd'
									} ]
						},
						{
							xtype : 'fieldcontainer',
							anchor : '100%',
							layout : 'hbox',
							items : [
									{
										xtype : 'datefield',
										fieldLabel : 'Fr. Hours Day 1',
										labelWidth : 120,
										width : '35%',
										maxWidth : 230,
										format : Helper.getDefaultDateFormat(),
										reference : 'txtFrenchHoursDay1',
										name : 'frenchHoursDay1'
									},
									{
										xtype : 'datefield',
										fieldLabel : 'Fr. Hours Day 2',
										labelWidth : 100,
										margin : '0 0 0 10',
										width : '30%',
										maxWidth : 210,
										format : Helper.getDefaultDateFormat(),
										reference : 'txtFrenchHoursDay2',
										name : 'frenchHoursDay2'
									},
									{
										xtype : 'datefield',
										fieldLabel : 'Fr. Hours Day 3',
										labelWidth : 100,
										margin : '0 0 0 10',
										width : '30%',
										maxWidth : 210,
										format : Helper.getDefaultDateFormat(),
										reference : 'txtFrenchHoursDay3',
										name : 'frenchHoursDay3'
									},
									{
										xtype : 'datefield',
										fieldLabel : 'Fr. Hours Day 4',
										labelWidth : 100,
										margin : '0 0 0 10',
										width : '30%',
										maxWidth : 210,
										format : Helper.getDefaultDateFormat(),
										reference : 'txtFrenchHoursDay4',
										name : 'frenchHoursDay4'
									} ]
						},
						{
							xtype : 'fieldcontainer',
							anchor : '100%',
							layout : 'hbox',
							items : [
									{
										xtype : 'datefield',
										fieldLabel : 'Fr. Hours Day 5',
										labelWidth : 120,
										width : '35%',
										maxWidth : 230,
										format : Helper.getDefaultDateFormat(),
										reference : 'txtFrenchHoursDay5',
										name : 'frenchHoursDay5'
									},
									{
										xtype : 'datefield',
										fieldLabel : 'Fr. Hours Day 6',
										labelWidth : 100,
										margin : '0 0 0 10',
										width : '30%',
										maxWidth : 210,
										format : Helper.getDefaultDateFormat(),
										reference : 'txtFrenchHoursDay6',
										name : 'frenchHoursDay6'
									},
									{
										xtype : 'datefield',
										fieldLabel : 'Fr. Hours Day 7',
										labelWidth : 100,
										margin : '0 0 0 10',
										width : '30%',
										maxWidth : 210,
										format : Helper.getDefaultDateFormat(),
										reference : 'txtFrenchHoursDay7',
										name : 'frenchHoursDay7'
									},
									{
										xtype : 'checkbox',
										fieldLabel : 'CFWT Exempt',
										labelWidth : 100,
										margin : '0 0 0 10',
										width : '30%',
										maxWidth : 210,
										name : 'isCfwtExempt'
									} ]
						},
						{
							xtype : 'fieldcontainer',
							anchor : '100%',
							layout : 'hbox',
							defaults : {
								xtype : 'checkbox',
								inputValue : 1,
								uncheckedValue : 0
							},
							items : [
									{
										fieldLabel : 'Suppress Regular Pay',
										labelWidth : 130,
										width : '35%',
										maxWidth : 230,
										name : 'isSuppressRegPay'
									},
									{
										fieldLabel : 'Internal Use Only',
										labelWidth : 150,
										margin : '0 0 0 10',
										width : '30%',
										maxWidth : 210,
										name : 'isInternalUse'
									},
									{
										xtype : 'customtextfield',
										fieldLabel : 'Check Memo',
										labelWidth : 100,
										margin : '0 0 0 10',
										width : '43%',
										maxWidth : 430,
										name : 'checkMemo'
									} ]
						},
						{
							xtype : 'fieldcontainer',
							anchor : '100%',
							layout : 'hbox',
							items : [
									{
										xtype : 'combo',
										fieldLabel : 'Client/Production Job Number',
										labelWidth : 120,
										width : '40%',
										maxWidth : 410,
										name : 'clientProductionJobNumberId'
									},
									{
										xtype : 'tbspacer',
										width : 40
									},
									{
										xtype : 'customtextfield',
										fieldLabel : 'Signatory Number',
										labelWidth : 100,
										margin : '5 0 0 10',
										width : '25%',
										maxWidth : 185,
										name : 'signatoryNumber'
									},
									{
										xtype : 'button',
										iconCls : 'magnifier-icon',
										tooltip : 'Find Signatory',
										margin : '5 0 0 0'
									// listeners : {
									// click :
									// 'onFindSignatoryBtnClick'
									// }
									},
									{
										xtype : 'customtextfield',
										fieldLabel : 'Check Period Text (optional)',
										labelWidth : 100,
										margin : '0 0 0 10',
										width : '30%',
										maxWidth : 210,
										name : 'checkPayPeriodOverride'
									} ]
						} ]
			},

			{
				xtype : 'container',
				layout : 'hbox',
				padding : '5 5 0 0',
				items : [ {
					xtype : 'displayfield',
					fieldLabel : 'Last updated By',
					labelWidth : 120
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
			} ]
});