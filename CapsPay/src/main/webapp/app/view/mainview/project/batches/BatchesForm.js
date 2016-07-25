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
		//enableOverflow : true,
		defaults : {
			xtype : 'button'
		},
		items : [ {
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
			text : 'Refresh List',
			iconCls : 'refresh-icon',
			handler : 'onRefreshBtnClick',
			reference : 'refreshBtn'
		}, {
			xtype : 'tbseparator',
			reference : 'refreshBtnSep'
		}, {
			text : 'Clear Filter',
			iconCls : 'clearFilter-icon',
			disabled : true,
			handler : 'onClearFilterBtnClick',
			reference : 'clearFilterBtn'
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
						/*{
							xtype : 'customtextfield',
							fieldLabel : 'Batch Id',
							anchor : '40%',
							maxLength : 15,
							hidden : true,
							name : 'batchId'
						},*/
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
							}, {
								xtype : 'label',
								text : '',
								reference : 'txtNoteMessage',
								labelWidth : 90,
								margin : '0 0 0 10',
								width : '35%',
								maxWidth : 200
							} ]
						},
						{
							xtype : 'customtextarea',
							fieldLabel : 'Batch Description',
							allowBlank : false,
							labelWidth : 130,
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
										allowBlank : false,
										labelWidth : 130,
										width : '35%',
										maxWidth : 240,
										format : Helper.getDefaultDateFormat(),
										reference : 'txtWorkStartDate',
										name : 'workStartDate',
										listeners : {
											select : 'onworkStartDateChange'
										}
									},
									{
										xtype : 'datefield',
										fieldLabel : 'Due Date',
										labelWidth : 90,
										margin : '0 0 0 10',
										width : '30%',
										maxWidth : 200,
										format : Helper.getDefaultDateFormat(),
										reference : 'txtDueDate',
										name : 'dueDate'
									}, {
										xtype : 'displayfield',
										fieldLabel : 'Created',
										labelWidth : 60,
										margin : '0 0 0 10',
										// width : '20%',
										// maxWidth : 170,
										reference : 'payDate',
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
									},{
										xtype : 'displayfield',
										fieldLabel : 'blank',
										labelWidth : 130,
										width : '40%',
										maxWidth : 200,
										hidden : true,
										cls : 'displayfieldCls',
										reference : 'displayShootDays',
										labelStyle : 'visibility:hidden;'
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
										inputValue : 1,
										uncheckedValue : 0,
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
						height : 250,
						border : true,
						autoScroll : true,
						plugins : [ {
							ptype : 'cellediting',
							clicksToEdit : 1,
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
//									xtype: 'datecolumn',
									text : 'Shoot Date',
									dataIndex : 'shootDate',
									reference : 'shootDateCol',
//									renderer: Ext.util.Format.dateRenderer('m/d/Y - D'),
									flex : 1,
									editor : {
										xtype : 'datefield',
										submitFormat : 'm/d/Y - D',
										format : 'm/d/Y',
										minValue : '01/01/2010',
										reference : 'shootDatefield',
										name : 'shootDate'
									}
								},
								{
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
								},
								{
									text : 'General Crew Call',
									dataIndex : 'crewCallTime',
									reference : 'crewCallTimeCol',
									renderer:  Ext.util.Format.numberRenderer('0.00'),
									flex : 1,
									editor : {
										xtype : 'customnumberfield',
										decimalPrecision : 2,
										maxValue : 99,
										name : 'crewCallTime'
									}
								},
								{
									xtype : 'checkcolumn',
									text : 'Ndb',
									reference : 'isNdbFlagCol',
									dataIndex : 'isNdbFlag',
									flex : 1
									/*editor : {
										xtype : 'checkbox',
										name : 'isNdbFlag',
										reference : 'isNdbFlagCb',
										cls : 'x-grid-checkheader-editor'
									}*/
								},
								{
									xtype : 'checkcolumn',
									text : 'Working Meal',
									reference : 'isWalkingMealCol',
									dataIndex : 'isWalkingMeal',
									flex : 1
									/*editor : {
										xtype : 'checkbox',
										name : 'isWalkingMeal',
										reference : 'isWalkingMealCb',
										cls : 'x-grid-checkheader-editor'
									}*/
								},
								{
									xtype : 'checkcolumn',
									text : 'Grace Meal1',
									reference : 'isGraceMeal1Col',
									dataIndex : 'isGraceMeal1',
									flex : 1
									/*editor : {
										xtype : 'checkbox',
										name : 'isGraceMeal1',
										reference : 'isGraceMeal1Cb',
										cls : 'x-grid-checkheader-editor'
									}*/
								},
								{
									xtype : 'checkcolumn',
									text : 'Grace Meal2',
									reference : 'isGraceMeal2Col',
									dataIndex : 'isGraceMeal2',
									flex : 1
									/*editor : {
										xtype : 'checkbox',
										name : 'isGraceMeal2',
										reference : 'isGraceMeal2Cb',
										cls : 'x-grid-checkheader-editor'
									}*/
								},
								{
									xtype : 'checkcolumn',
									text : 'Grace Wrap',
									reference : 'isGraceWrapCol',
									dataIndex : 'isGraceWrap',
									flex : 1
									/*editor : {
										xtype : 'checkbox',
										name : 'isGraceWrap',
										reference : 'isGraceWrapCb',
										cls : 'x-grid-checkheader-editor'
									}*/
								},
								{
									text : 'Time In',
									reference : 'timeInCol',
									dataIndex : 'timeIn',
									renderer:  Ext.util.Format.numberRenderer('0.00'),
									hidden : true,
									flex : 1,
									editor : {
										xtype : 'customnumberfield',
										decimalPrecision : 2,
										maxValue : 99,
										name : 'timeIn'
									}
								},
								{
									text : 'Meal Out',
									reference : 'timeM1OutCol',
									dataIndex : 'timeM1Out',
									renderer:  Ext.util.Format.numberRenderer('0.00'),
									hidden : true,
									flex : 1,
									editor : {
										xtype : 'customnumberfield',
										decimalPrecision : 2,
										maxValue : 99,
										name : 'timeM1Out'
									}
								},
								{
									text : 'Meal In',
									reference : 'timeM1InCol',
									dataIndex : 'timeM1In',
									renderer:  Ext.util.Format.numberRenderer('0.00'),
									hidden : true,
									flex : 1,
									editor : {
										xtype : 'customnumberfield',
										decimalPrecision : 2,
										maxValue : 99,
										name : 'timeM1In'
									}
								},
								{
									text : 'Time Out',
									reference : 'timeOutCol',
									dataIndex : 'timeOut',
									renderer:  Ext.util.Format.numberRenderer('0.00'),
									hidden : true,
									flex : 1,
									editor : {
										xtype : 'customnumberfield',
										decimalPrecision : 2,
										maxValue : 99,
										name : 'timeOut'
									}
								},
								{
									text : 'Tk1 Val',
									reference : 'tk1ValueCol',
									dataIndex : 'tk1Value',
									hidden : true,
									flex : 1,
									editor : {
										xtype : 'customtextfield',
										name : 'tk1Value'
									}
								},
								{
									text : 'Tk2 Val',
									dataIndex : 'tk2Value',
									hidden : true,
									flex : 1,
									editor : {
										xtype : 'customtextfield',
										name : 'tk2Value'
									}
								},
								{
									text : 'Tk3 Val',
									dataIndex : 'tk3Value',
									hidden : true,
									flex : 1,
									editor : {
										xtype : 'customtextfield',
										name : 'tk3Value'
									}
								},
								{
									text : 'Tk4 Val',
									dataIndex : 'tk4Value',
									hidden : true,
									flex : 1,
									editor : {
										xtype : 'customtextfield',
										name : 'tk4Value'
									}
								},
								{
									text : 'Tk5 Val',
									dataIndex : 'tk5Value',
									hidden : true,
									flex : 1,
									editor : {
										xtype : 'customtextfield',
										name : 'tk5Value'
									}
								},
								{
									text : 'Tk6 Val',
									dataIndex : 'tk6Value',
									hidden : true,
									flex : 1,
									editor : {
										xtype : 'customtextfield',
										name : 'tk6Value'
									}
								},
								{
									text : 'Tk7 Val',
									dataIndex : 'tk7Value',
									hidden : true,
									flex : 1,
									editor : {
										xtype : 'customtextfield',
										name : 'tk7Value'
									}
								},
								{
									text : 'Tk8 Val',
									dataIndex : 'tk8Value',
									hidden : true,
									flex : 1,
									editor : {
										xtype : 'customtextfield',
										name : 'tk8Value'
									}
								},
								{
									text : 'Tk9 Val',
									dataIndex : 'tk9Value',
									hidden : true,
									flex : 1,
									editor : {
										xtype : 'customtextfield',
										name : 'tk9Value'
									}
								},
								{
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
								} ]
					} ]
				} ]
			},
			
			{
				xtype : 'box',
				hidden : false,
				reference : 'horizontalLine',
				autoEl : {
					tag : 'hr'
				}
			},
			
			//batchesForm2
			{
				xtype : 'form',
				border : false,
				reference : 'batchesForm2',
				items : [{
					xtype : 'fieldcontainer',
					reference : 'formBatch2',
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
											selectOnFocus : true,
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
											selectOnFocus : true,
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
											selectOnFocus : true,
											fieldLabel : 'Batch Type',
											labelWidth : 120,
											width : '35%',
											maxWidth : 290,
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
											name : 'batchType'
										},
										{
											xtype : 'combo',
											selectOnFocus : true,
											fieldLabel : 'Project Special Rule',
											labelWidth : 120,
											margin : '0 0 0 10',
											width : '35%',
											maxWidth : 290,
											valueField : 'lookupId',
											displayField : 'value',
											queryMode : 'local',
	//										forceSelection : true,
											listConfig : {
												minWidth : 200
											},
											bind : {
												store : '{specialRuleComboList}'
											},
											reference : 'projectSpecialRuleIdCmb',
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
											reference : 'isWaiveMpCb',
											name : 'isWaiveMp'
										},
										{
											xtype : 'displayfield',
											fieldLabel : 'blank',
											width : '35%',
											labelWidth : 120,
											maxWidth : 230,
											cls : 'displayfieldCls',
											reference : 'isWaiveDisplayField',
											labelStyle : 'visibility:hidden;'
										},
										{
											fieldLabel : 'Ignore Premium OT',
											labelWidth : 100,
											margin : '0 0 0 10',
											width : '30%',
											maxWidth : 210,
											reference : 'isIgnorePremiumOTCb',
											name : 'isIgnorePremiumOT'
										},
										{
											fieldLabel : "Ignore Producer's Week",
											labelWidth : 150,
											margin : '0 0 0 10',
											width : '30%',
											maxWidth : 210,
											reference : 'isIgnoreProducersWeekCb',
											name : 'isIgnoreProducersWeek'
										},
										{
											xtype : 'combo',
											selectOnFocus : true,
											fieldLabel : 'Work Zone',
											labelWidth : 100,
											margin : '0 0 0 10',
											width : '30%',
											maxWidth : 210,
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
											reference : 'isUseFrenchHoursCb',
											name : 'isUseFrenchHours',
											listeners : {
												change : 'onUseFrenchHoursChecked'
											}
										},
										{
											fieldLabel : 'Allow Walking Meals',
											labelWidth : 100,
											margin : '0 0 0 10',
											width : '30%',
											maxWidth : 210,
											reference : 'isAllowWalkingMealsCb',
											name : 'isAllowWalkingMeals'
										},
										{
											fieldLabel : 'Travel at OT Prem Rate',
											labelWidth : 150,
											margin : '0 0 0 10',
											width : '30%',
											maxWidth : 210,
											disabled : true,
											reference : 'isTravelAtOTPremRateCb',
											name : 'isTravelAtOTPremRate'
										},
										{
											fieldLabel : 'Default On-Prod',
											labelWidth : 100,
											margin : '0 0 0 10',
											width : '30%',
											maxWidth : 210,
											reference : 'isDefaultOnProdCb',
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
											inputValue : 1,
											uncheckedValue : 0,
											reference : 'cbIsCfwtExempt',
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
											labelWidth : 120,
											width : '35%',
											maxWidth : 230,
											reference : 'isSuppressRegPayCb',
											name : 'isSuppressRegPay'
										},
										{
											fieldLabel : 'Internal Use Only',
											labelWidth : 100,
											margin : '0 0 0 10',
											width : '30%',
											maxWidth : 210,
											reference : 'isInternalUseCb',
											name : 'isInternalUse'
										},
										{
											xtype : 'customtextfield',
											fieldLabel : 'Check Memo',
											labelWidth : 100,
											margin : '0 0 0 10',
											width : '43%',
											maxWidth : 430,
											reference : 'txtcheckMemo',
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
											selectOnFocus : true,
											fieldLabel : 'Client/Production Job Number',
											labelWidth : 120,
											width : '40%',
											maxWidth : 410,
											valueField : 'clientProductionJobNumberId',
											displayField : 'productionJobNumberDescription',
											queryMode : 'local',
	//										forceSelection : true,
											bind : {
												store : '{clientProdJobNumberComboList}'
											},
											reference : 'clientProductionJobNumberCmb',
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
											margin : '0 0 0 10',
											width : '25%',
											maxWidth : 190,
											reference : 'txtSignatoryNumber',
											name : 'signatoryNumber'
										},
										{
											xtype : 'button',
											iconCls : 'magnifier-icon',
											tooltip : 'Find Signatory',
											cls : 'searchButton',
											margin : '7 0 0 0',
											listeners : {
												click : 'onFindSignatoryBtnClick'
											}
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
					}]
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
			} ]
});