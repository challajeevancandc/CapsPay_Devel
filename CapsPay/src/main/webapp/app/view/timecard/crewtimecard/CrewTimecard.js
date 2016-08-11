/**
 * crew timecard view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.timecard.crewtimecard.CrewTimecard', {
					extend : 'Ext.form.Panel',
					xtype : 'crewtimecard',
					requires : [
							'Ext.container.Container',
							'CapsPay.view.timecard.crewtimecard.CrewTimecardController',
							'CapsPay.view.timecard.crewtimecard.CrewTimecardModel',
							'CapsPay.view.common.CustomGrid' ,
							'CapsPay.view.common.ComboGrid',
							'Ext.PagingToolbar',
							'Ext.grid.plugin.CellEditing'],
					controller : 'crewtimecard-viewctrl',
					viewModel : {
						type : 'crewtimecard-viewmodel'
					},
					scrollable : true,
					/*layout : {
						type : 'vbox',
						align : 'stretch'
					},*/
					tbar : [
							{
								xtype : 'fieldcontainer',
								reference : 'employeeDetailPanel',
								layout : {
									type : 'column',
									pack : 'start'
								},
								items : [ {
									columnWidth : .40,
									xtype : 'combo',
									selectOnFocus : true,
									valueField : 'searchType',
									displayField : 'searchBy',
									reference : 'empSearchCombo',
									value : 'SSN',
									queryMode : 'local',
									forceSelection : true,
									bind : {
										store : '{eorEmployeeSearchComboList}'
									},
									listConfig : {
										minWidth : 300
									},
									name : '',
									listeners : {
										change : 'onEmpSearchComboSelect'
									}
								}, {
									columnWidth : .25,
									//width : 100,
									xtype : 'textfield',
									margin : '0 0 0 10',
									reference : 'txtSSN',
									width : '100%',
									maxWidth : 100,
//									name : 'ssn',
									maskType: 'ssn',
									maskRe: /[+0-9]/,
									hasFocus : true,
									listeners : {
										specialkey : 'onEnterKeyPressed'
									}
								},{
									columnWidth : .25,
									xtype : 'customtextfield',
									margin : '0 0 0 10',
									reference : 'txtEmployee',
									hidden : true,
									width : '100%',
									maxWidth : 100,
									name : '',
									listeners : {
										specialkey : 'onEnterKeyPressed'
									}
								},{
									columnWidth : .25,
									xtype : 'customtextfield',
									margin : '0 0 0 10',
									reference : 'txtEmployee1',
									hidden : true,
									width : '100%',
									maxWidth : 100,
									name : '',
									listeners : {
										specialkey : 'onEnterKeyPressed'
									}
								} ]
							}
							,{
						xtype : 'displayfield',
						style : 'font-weight : bold;',
						width : 400,
						style : 'font-weight : bold;',
						//text : 'Project: TEST  Batch: 199626',
						reference : 'projectInfoLbl'
					},'->',{
						xtype : 'displayfield',
						style : 'font-weight : bold;',
						//text : 'Last Computed By: kshahu  On: Tue Dec 15 16:24:51 GMT+530 2015',
						reference : 'computedByInfoLbl'
					}],
					
					items : [{
						xtype : 'form',
						reference : 'crewTimecardForm',
						layout : {
							type : 'vbox',
							align : 'stretch'
						},
						//layout : 'fit',
						items : [
									{
										//region : 'north', 
										xtype : 'form',
										reference : 'timecardHeaderPanel',
										height : 280,
										margin : '1 2 1 2',
										layout : 'vbox',
										items : [
												{
													xtype : 'fieldcontainer',
													//margin : '5 5 5 5',
													layout : {
														type : 'hbox'
													},
													defaults : {
														labelAlign : 'top',
														labelStyle : 'font-weight : bold;',
														labelSeparator : ""
													},
													items : [
													         {
													        	 xtype : 'hiddenfield',
													        	 reference : 'projectEmployeeField',
													        	 name : 'projectEmployeeId'
													         },
													         {
													        	 xtype : 'hiddenfield',
													        	 name : 'contractType'
													         },
													         {
													        	 xtype : 'hiddenfield',
													        	 name : 'employeeId'
													         },
													          {
													        	 xtype : 'hiddenfield',
													        	 name : 'timecardTypeId'
													         },
													         {
													        	 xtype : 'hiddenfield',
													        	 reference : 'timecardHeaderId',
													        	 name : 'timecardHeaderId'
													         },
													         {
													        	 xtype : 'hiddenfield',
													        	 reference : 'unionLocalId',
													        	 name : 'unionLocalId'
													         },
													          {
													        	 xtype : 'hiddenfield',
													        	 name : 'timecardType'
													         },		
													         {
																xtype : 'hiddenfield',
																name : 'eorEmployeeId',
																reference : 'eorEmployeeIdField'
															},
															{
																xtype : 'displayfield',
																margin : '0 0 0 5',
																fieldLabel : 'EID',
																width : 150,
																//value : '606019656',
																name : 'ssn',
																labelClsExtra : 'timecardCls',
																reference : 'ssnField'
															},
															{
																xtype : 'displayfield',
																fieldLabel : 'Last Name',
																width : 150,
																name : 'lastName',
																labelClsExtra : 'timecardCls',
																reference : 'lastNameField'
															},
															{
																xtype : 'customtextfield',
																fieldLabel : 'Last Name',
																width : 150,
																name : 'lastName',
																hidden : true,
																margin : '0 5 0 0',
																reference : 'lastNameTextField'
															},
															{
																xtype : 'displayfield',
																fieldLabel : 'First Name',
																width : 150,
																name : 'firstName',
																labelClsExtra : 'timecardCls',
																reference : 'firstNameField'
															},
															{
																xtype : 'customtextfield',
																fieldLabel : 'First Name',
																width : 150,
																name : 'firstName',
																hidden : true,
																reference : 'firstNameTextField'
															},
															{
																xtype : 'displayfield',
																fieldLabel : 'Employee Type',
																//value : 'W2',
																width : 100,
																name : 'employeeTypeName',
																labelClsExtra : 'timecardCls',
																reference : 'employeeTypeField'
															},
															{
																xtype : 'displayfield',
																fieldLabel : 'Address',
																width : 350,
																//value : '7650 ISABEL DR COTATI CA 94931-4134',
																//hidden : true,
																name : 'fullAddress',
																labelClsExtra : 'timecardCls',
																reference : 'addressField'
															},
															{
																xtype : 'displayfield',
																fieldLabel : 'Corporation Name',
																name : 'corporationName',
																labelClsExtra : 'timecardCls',
																// hidden : true,
																reference : 'corporationNameField'
															}
															]
												}, {
													xtype : 'fieldcontainer',
													//margin : '5 5 5 5',
													layout : {
														type : 'hbox'
													},
													defaults : {
														labelAlign : 'top',
														labelStyle : 'font-weight : bold;',
														labelSeparator : ""
													},
													items : [ {
																	xtype : 'datefield',
																	fieldLabel : 'Start of Week',
																	margin : '0 0 0 5',
																	width : 100,
																	format : 'm/d/Y',
																	submitFormat : 'm/d/Y',
																	name : 'startOfWeek',
																	qtip: "Date of the start of the week.",
																	tooltip : 'Date of the start of the week.',
																	labelClsExtra : 'timecardCls',
																	reference : 'startofWeekField',
																	listeners : {
																		change : 'setGridDates'
																	}
																},
																{
																	xtype : 'displayfield',
																	fieldLabel : 'Start of Week',
																	margin : '0 0 0 5',
																	width : 100,
																	reference : 'startofWeekDspField',
																	fieldCls : 'displayfield-crew',
																	hidden : true
																},
																{
																	xtype : 'combo',
																	width : 200,
																	selectOnFocus : true,
																	valueField : 'projectLocationId',
																	displayField : 'locationCode',
																	queryMode : 'local',
																	margin : '0 0 0 5',
																	//labelWidth : 90,
																	//forceSelection : true,
																	//allowBlank : false,
																	fieldLabel : 'Work Location',
																	reference : 'workLocationCombo',
																	name : 'projectLocationId',
																	labelClsExtra : 'timecardCls',
																	bind : {
																		store : '{workLocationComboList}'
																	},
																	listeners : {
																		select : 'onWorkLocationSelect'
																	}
																},
																{
																	xtype : 'displayfield',
																	fieldLabel : 'Work Location',
																	width : 200,
																	margin : '0 0 0 5',
																	fieldCls : 'displayfield-crew',
																	hidden : true,
																	reference : 'workLocationComboDspField'
																},
																 {
																	xtype : 'checkbox',
																	margin : '0 0 0 5',
																	width : 100,
																	labelWidth : 80,
																	fieldLabel : 'CFWT Exempt',
																	inputValue : 1,
																	uncheckedValue : 0,
																	reference : 'isCwftExemptCheckBox',
																	labelClsExtra : 'timecardCls',
																	name : 'isCfwtExempt'
																},
																{
																	xtype : 'checkbox',
																	margin : '0 0 0 5',
																	width : 200,
																	fieldLabel :'Sick Time Accrual',
																	inputValue : 1,
																	uncheckedValue : 0,
																	reference : 'sickTimeAccrualCheckBox',
																	name : 'isSickTimeAccrual',
																	labelClsExtra : 'timecardCls'
																} ]
												}, {
													xtype : 'fieldcontainer',
													//margin : '5 5 5 5',
													layout : {
														type : 'hbox'
													},
													defaults : {
														labelAlign : 'top',
														labelStyle : 'font-weight : bold;',
														labelSeparator : ""
													},
													items : [{
																	xtype : 'combo',
																	margin : '0 0 0 5',
																	width : 100,
																	//margin : '0 0 0 5',
																	//labelWidth : 90,
																	fieldLabel : 'Union Local',
																	selectOnFocus : true,
																	//allowBlank : false,
																	//forceSelection : true,
																	labelClsExtra : 'timecardCls',
																	bind : {
																		store : '{unionLocalComboList}'
																	},
																	listConfig : {
																		minWidth : 300
																	},
																	valueField : 'unionId',//'contractUnionId',
																	displayField : 'unionId',
																	queryMode : 'local',
																	name : 'unionId',
																	reference : 'unionLocalCombo',
																	labelClsExtra : 'timecardCls',
																	listeners : {
																		select : 'onUnionLocalSelect'
																	}
																},
																{
																	xtype : 'displayfield',
																	margin : '0 0 0 5',
																	width : 100,
																	//labelWidth : 90,
																	fieldLabel : 'Union Local',
																	labelClsExtra : 'timecardCls',
																	fieldCls : 'displayfield-crew',
																	hidden : true,
																	reference : 'unionLocalComboDspField'
																},
																{
																	xtype : 'combo',
																	margin : '0 0 0 5',
																	fieldLabel :'Job Title',
																	width : 340,
																	selectOnFocus : true,
																	//allowBlank : false,
																	//forceSelection : true,
																	labelClsExtra : 'timecardCls',
																	reference : 'jobTitleCombo',
																	bind : {
																		store : '{jobTitleComboList}'
																	},
																	listConfig : {
																		minWidth : 300
																	},
																	//valueField : 'contractUnionScheduleOccupationId',
																	valueField : 'occupationCode',
																	displayField : 'description',
																	/*tpl: Ext.create('Ext.XTemplate',
															                  '<tpl for=".">',
															                   '<div class="x-boundlist-item">',
															                     '{occupationCode} - {description}',
															                   '</div>',
															                  '</tpl>'
																	),*/
																	queryMode : 'local',
																	//name : 'contractUnionScheduleOccupationId',
																	name : 'occupationCode',
																	listeners : {
																		select : 'onJobTitleSelect'
																	}
																},
																{
																	xtype : 'displayfield',
																	margin : '0 0 0 5',
																	fieldLabel :'Job Title',
																	width : 340,
																	labelClsExtra : 'timecardCls',
																	fieldCls : 'displayfield-crew',
																	hidden : true,
																	reference : 'jobTitleComboDspField'
																},
																{
																	xtype : 'combo',
																	width : 100,
																	selectOnFocus : true,
																	labelClsExtra : 'timecardCls',
																	valueField : 'type',
																	displayField : 'type',
																	queryMode : 'local',
																	margin : '0 0 0 5',
																	//forceSelection : true,
																	//allowBlank : false,
																	fieldLabel : 'Tax Frequency',
																	reference : 'taxFrequencyCombo',
																	name : 'taxFrequency',
																	bind : {
																		store : '{taxFrequencyComboList}'
																	}
																},
																{
																	xtype : 'combo',
																	margin : '0 0 0 5',
																	fieldLabel : 'Client/Production Job Number',
																	labelClsExtra : 'timecardCls',
																	selectOnFocus : true,
																	reference : 'clientProdJobNumberCombo',
																	bind : {
																		store : '{clientProductionJobNumberComboList}'
																	},
																	listConfig : {
																		minWidth : 300
																	},
																	valueField : 'clientProductionJobNumberId',
																	displayField : 'productionJobNumberDescription',
																	queryMode : 'local',
																	name : 'clientProductionJobNumberId'
																} ]
												}, {
													xtype : 'fieldcontainer',
													margin : '0 5 0 5',
													layout : {
														type : 'hbox'
													},
													defaults : {
														labelAlign : 'top',
														labelStyle : 'font-weight : bold;',
														labelClsExtra : 'timecardCls',
														margin : '0 0 0 5',
														labelSeparator : ""
													},
													items : [{
																	xtype : 'displayfield',
																	margin : '0 10 0 0',
																	fieldLabel : 'Studio',
																	//hidden : true,
																	labelStyle : 'visibility : hidden;',
																	reference : 'studioDspField',
																	value : 'Studio'
															}, {
																	xtype : 'customnumberfield',
																	fieldLabel :'Neg. Rate',
																	margin : '0 0 0 0',
																	width : 100,
																	/*hideTrigger: true,
															        keyNavEnabled: false,
															        mouseWheelEnabled: false,
															        allowNegative: false,
															        allowDecimals : true,*/
																	maxValue : 999999999,
//																	decimalSeparator : '.',
																	decimalPrecision : 6,
																	maxLength : 14,
//																	value : '',
																	name : 'negotiationRate',
																	reference : 'negotiatedRateField'/*,
																	renderer : Ext.util.Format.numberRenderer('0.000000')*/
															},
															{
																xtype : 'displayfield',
																fieldLabel :'Neg. Rate',
																fieldCls : 'displayfield-crew',
																width : 100,
																maxValue : 999999999,
																maxLength : 14,
																hidden : true,
																reference : 'negotiatedRateDspField'
															},
															{
																xtype : 'combo',
																width : 70,
																fieldLabel : 'Rate Unit',
																selectOnFocus : true,
																//allowBlank : false,
																//forceSelection : true,
																bind : {
																	store : '{rateUnitComboList}'
																},
																valueField : 'rateUnit',
																displayField : 'description',
																queryMode : 'local',
																name : 'rateUnit',
																reference : 'rateUnitCombo',
																listeners : {
																	select : 'onRateUnitSelect'
																}
															},
															{
																xtype : 'displayfield',
																width : 70,
																fieldLabel : 'Rate Unit',
																fieldCls : 'displayfield-crew',
																hidden : true,
																reference : 'rateUnitComboDspField'
															},
															{
																xtype : 'numberfield',
																fieldLabel :'Guar. Hours',
																maxLength : 7,
																maxValue : 99,
																width : 80,
																hideTrigger: true,
														        keyNavEnabled: false,
														        mouseWheelEnabled: false,
														        allowNegative: false,
														        allowDecimals : true,
														        decimalSeparator : '.',
																decimalPrecision : 6,
																value : '',
																name : 'guaranteeHours',
																reference : 'guaranteedHoursField'
															},
															{
																xtype : 'displayfield',
																fieldLabel :'Guar. Hours',
																fieldCls : 'displayfield-crew',
																width : 80,
																hidden : true,
																reference : 'guaranteedHoursDspField'
															},
															{
																xtype : 'customnumberfield',
																fieldLabel :'Hourly Rate',
																maxLength : 11,
																maxValue : 10000,
																width : 80,
																decimalPrecision : 4,
																name : 'hourlyPayRate',
																reference : 'hourlyRateField'
															},
															{
																xtype : 'displayfield',
																fieldLabel :'Hourly Rate',
																fieldCls : 'displayfield-crew',
																width : 80,
																hidden : true,
																reference : 'hourlyRateDspField'
															},
															{
																xtype : 'checkbox',
																width : 115,
																fieldLabel :'Pay Premium OT',
																name : 'isPayPremiumOt',
																reference : 'payPremiumOTCheckBox',
																checked : true,
																inputValue : 1,
																uncheckedValue : 0
															},{
																xtype : 'numberfield',
																fieldLabel :'Scale OT Rate',
																maxLength : 9,
																maxValue : 100000,
																width : 100,
																hidden :true,
																hideTrigger: true,
														        keyNavEnabled: false,
														        mouseWheelEnabled: false,
														        allowNegative: false,
														        allowDecimals : true,
																decimalSeparator : '.',
																decimalPrecision : 2,
																value : '',
																name : 'scaleOtRate',
																reference : 'scaleOTRateField'
															},
															{
																xtype : 'displayfield',
																fieldLabel :'Scale OT Rate',
																fieldCls : 'displayfield-crew',
																width : 100,
																hidden :true,
																reference : 'scaleOTRateDspField'
															},
															{
																xtype : 'customnumberfield',
																minValue : 0, //prevents negative numbers
															    // Remove spinner buttons, and arrow key and mouse wheel listeners
															    hideTrigger : true,
															    keyNavEnabled : false,
															    mouseWheelEnabled : false,
																fieldLabel :'Guar. Days',
																maxLength : 5,
																maxValue : 7,
																width : 80,
																hidden :true,
																decimalPrecision : 0,
																allowDecimals : false,
																value : '',
																name : 'guaranteeDays',
																reference : 'guaranteedDaysField'
															},
															{
																xtype : 'displayfield',
																fieldLabel :'Guar. Days',
																fieldCls : 'displayfield-crew',
																width : 80,
																hidden :true,
																reference : 'guaranteedDaysDspField'
															},
															{
																xtype : 'checkbox',
																width : 150,
																fieldLabel :'Allow Partial Work Week',
																name : 'isAllowPartialWorkWeek',
																reference : 'allowPartialWorkWeekCheckBox',
																inputValue : 1,
																uncheckedValue : 0
															},
															{
																xtype : 'combo',
																width : 100,
																selectOnFocus : true,
																valueField : 'hireLocationId',
																displayField : 'hireLocationName',
																queryMode : 'local',
																//labelWidth : 90,
																//forceSelection : true,
																//allowBlank : false,
																fieldLabel : 'Hire Location',
																reference : 'hireLocationCombo',
																name : 'hireLocationId',
																listConfig : {
																	minWidth : 300
																},
																
																bind : {
																	store : '{hireLocationComboList}'
																}
															},
															{
																xtype : 'numberfield',
															    minValue : 0, //prevents negative numbers
															    // Remove spinner buttons, and arrow key and mouse wheel listeners
															    hideTrigger : true,
															    keyNavEnabled : false,
															    mouseWheelEnabled : false,
																fieldLabel :'Day Override',
																maxLength : 1,
																maxValue : 7,
																width : 85,
																decimalPrecision : 0 ,
																name : 'dayOverride',
																reference : 'dayOverrideField'
															} ]
												},
												
												{
													xtype : 'fieldcontainer',
													margin : '0 5 0 5',
													layout : {
														type : 'hbox'
													},
													defaults : {
														//labelAlign : 'top',
														//labelStyle : 'font-weight : bold;',
														labelSeparator : ""
													},
													reference : 'distantFieldSet',
													items : [{
																xtype : 'displayfield',
																width : 40,
																//margin : '0 0 0 5',
																fieldLabel : 'Distant'
															},{
																xtype : 'displayfield',
																margin : '0 0 0 10',
																reference : 'distantNegotiateRateField',
																width : 100,
																name  : 'distantPayRate'//,
																//fieldLabel : 'Distant Neg. Rate'
															},
															{
																xtype : 'displayfield',
																margin : '0 0 0 10',
																submitValue : false,
																width : 70
															},
															
															{
																xtype : 'displayfield',
																margin : '0 0 0 10',
																reference : 'distantGuaranteeHoursField',
																width : 80,
																name  : 'distantGuaranteeHours'//,
																//fieldLabel : 'Distant Guar. Hours'
															},{
																xtype : 'displayfield',
																margin : '0 0 0 10',
																reference : 'distantHourlyRateField',
																width : 80,
																name  : 'distantHourlyPayRate'//,
																//fieldLabel : 'Distant Hourly Rate'
															},{
																xtype : 'displayfield',
																margin : '0 0 0 10',
																reference : 'distantScaleOtRateField',
																width  : 100,
																name  : 'distantHourlyOtRate'//,
																//fieldLabel : 'Distant Scale OT Rate'
															},{
																xtype : 'displayfield',
																margin : '0 0 0 10',
																reference : 'distantGuaranteeDaysField',
																width  : 80,
																name  : 'distantGuaranteeDays'//,
																//fieldLabel : 'Distant Guar. Days'
															}]
												},
												
												{
													xtype : 'fieldcontainer',
													reference : 'trackingKeysFieldSet',
//													margin : '5 0 0 0',
													layout : {
														type : 'hbox'
													},
													//reference : 'trackingKeysSetField',
													defaults : {
														xtype : 'textfield',
														labelAlign : 'top',
														labelStyle : 'font-weight : bold;',
														labelSeparator : "",
														labelClsExtra : 'timecardCls',
														margin : '0 0 0 5',
														style : 'border-color:red',
														width : 120
													},
													items : [{
														fieldLabel : 'TK1',
														reference : 'tk1Name',
														name : 'tk1Value'
													},{
														fieldLabel : 'TK2',
														reference : 'tk2Name',
														name : 'tk2Value'
													},{
														fieldLabel : 'TK3',
														reference : 'tk3Name',
														name : 'tk3Value'
													},{
														fieldLabel : 'TK4',
														reference : 'tk4Name',
														name : 'tk4Value'
													},{
														fieldLabel : 'TK5',
														reference : 'tk5Name',
														name : 'tk5Value'
													},{
														fieldLabel : 'TK6',
														reference : 'tk6Name',
														name : 'tk6Value'
													},{
														fieldLabel : 'TK7',
														reference : 'tk7Name',
														name : 'tk7Value'
													},{
														fieldLabel : 'TK8',
														reference : 'tk8Name',
														name : 'tk8Value'
													},{
														fieldLabel : 'TK9',
														reference : 'tk9Name',
														name : 'tk9Value'
													},{
														fieldLabel : 'TK10',
														reference : 'tk10Name',
														name : 'tk10Value'
													}]
												}
												]
									},
									
									{
										//region : 'center', // center region is required, no width/height specified
										xtype : 'grid',
										scrollable : true,
										rowLines : true ,
										columnLines : true ,
										bind : {
											store : '{timecardDayList}'
										},
//										autoHeight : true,
										height : 435,
										selModel: 'cellmodel',
									    plugins: {
									        ptype: 'cellediting',
									        clicksToEdit: 1
									    },
										//flex : 1,
										reference : 'crewTimecardGrid',
										columns : {
									        defaults : {
									            menuDisabled : true,
									            sortable : false
									        },
									        viewConfig : {
									        	forceFit:true
											    /*listeners : {
											    	refresh : function(dataview) {
													Ext.each(dataview.panel.columns,function(column) {
														if (column.autoSizeColumn === true)
														column.autoSize();
													})
												}
											    }*/
									        },
									        items : [{
									        	xtype : 'actioncolumn',
									        	width : 30,
									        	margin : '0 5 0 0',
							                    icon: 'resources/images/deleted.png',
							                    listeners : {
									        		click : 'deleteEntry'
									        	}								        	
									        },{
												text : '',
												dataIndex : 'gridDate',
												hideable : false,
												width : 50,
												renderer : function (value, metaData) {
													return Ext.Date.format(new Date(value + ' '), 'D');
												}
											},
											{
												text : 'Date',
												dataIndex : 'gridDate',
												hideable : false,
												renderer : function (value) {
													return Ext.Date.format(new Date(value + ' '), 'm/d/y');
												},
												width : 75
											},
											{
												xtype : 'checkcolumn',
												text : 'Holiday',
												dataIndex : 'isHoliday',
												reference : 'holidayColumn',
//												flex : 1,
												align : 'center',
												hideable : false,
												renderer: function (value, metaData, record) {
												    return (record.get('isContractUnionHoliday') == 0) ? '' : this.defaultRenderer(value, metaData);
												},
												listeners: {
									                beforecheckchange: function(checkcolumn, rowIndex, checked, eOpts) {
														 var row = this.getView().getRow(rowIndex),
												            record = this.getView().getRecord(row);
												        return (record.get('isContractUnionHoliday') != 0);
													}
									            },
												minWidth : 60
											},
											{
												text : 'Day',
												dataIndex : 'gridDayNumber',
												reference : 'consecutiveDayNumberColumn',
												align : 'right',
												//hidden : true,
												hideable : false,
												/*editor : {
													xtype : 'numberfield',
													maxValue :  7,
													minValue : 0, //prevents negative numbers
												    // Remove spinner buttons, and arrow key and mouse wheel listeners
												    hideTrigger : true,
												    keyNavEnabled : false,
												    mouseWheelEnabled : false
												},*/
												width : 50
											},
											{
												text : 'Con',
												dataIndex : 'gridConsecutiveDay',
												reference : 'consecutiveColumn',
												align : 'right',
												//hidden : true,
												hideable : false,
												/*editor : {
													xtype : 'numberfield',
													maxValue :  7,
													minValue : 0, //prevents negative numbers
												    // Remove spinner buttons, and arrow key and mouse wheel listeners
												    hideTrigger : true,
												    keyNavEnabled : false,
												    mouseWheelEnabled : false
												},*/
												width : 70
											},
											{
												text : "Key 1",
												dataIndex : 'tk1Value',
												reference : 'tk1Column',
//												flex : 1,
												align : 'left',
												//hidden : true,
												hideable : false,
												editor : {
													xtype : 'textfield',
													maxLength : 10,
													selectOnFocus : true
												},
												minWidth : 55
											},
											{
												text : "Key 2",
												dataIndex : 'tk2Value',
												reference : 'tk2Column',
//												flex : 1,
												align : 'left',
												//hidden : true,
												hideable : false,
												editor : {
													xtype : 'textfield',
													maxLength : 10,
													selectOnFocus : true
												},
												minWidth : 55
											},
											{
												text : "Key 3",
												dataIndex : 'tk3Value',
												reference : 'tk3Column',
//												flex : 1,
												align : 'left',
												//hidden : true,
												hideable : false,
												editor : {
													xtype : 'textfield',
													maxLength : 10,
													selectOnFocus : true
												},
												minWidth : 55
											},
											{
												text : "Key 4",
												dataIndex : 'tk4Value',
												reference : 'tk4Column',
//												flex : 1,
												align : 'left',
												//hidden : true,
												hideable : false,
												editor : {
													xtype : 'textfield',
													maxLength : 10,
													selectOnFocus : true
												},
												minWidth : 55
											},
											{
												text : "Key 5",
												dataIndex : 'tk5Value',
												reference : 'tk5Column',
//												flex : 1,
												align : 'left',
												//hidden : true,
												hideable : false,
												editor : {
													xtype : 'textfield',
													maxLength : 10,
													selectOnFocus : true
												},
												minWidth : 55
											},
											{
												text : "Key 6",
												dataIndex : 'tk6Value',
												reference : 'tk6Column',
//												flex : 1,
												align : 'left',
												//hidden : true,
												hideable : false,
												editor : {
													xtype : 'textfield',
													maxLength : 10,
													selectOnFocus : true
												},
												minWidth : 55
											},
											{
												text : "Key 7",
												dataIndex : 'tk7Value',
												reference : 'tk7Column',
//												flex : 1,
												align : 'left',
												//hidden : true,
												hideable : false,
												editor : {
													xtype : 'textfield',
													maxLength : 10,
													selectOnFocus : true
												},
												minWidth : 55
											},
											{
												text : "Key 8",
												dataIndex : 'tk8Value',
												reference : 'tk8Column',
//												flex : 1,
												align : 'left',
												//hidden : true,
												hideable : false,
												editor : {
													xtype : 'textfield',
													maxLength : 10,
													selectOnFocus : true
												},
												minWidth : 55
											},
											{
												text : "Key 9",
												dataIndex : 'tk9Value',
												reference : 'tk9Column',
//												flex : 1,
												align : 'left',
												//hidden : true,
												hideable : false,
												editor : {
													xtype : 'textfield',
													maxLength : 10,
													selectOnFocus : true
												},
												minWidth : 55
											},
											{
												text : "Key 10",
												dataIndex : 'tk10Value',
												reference : 'tk10Column',
//												flex : 1,
												align : 'left',
												//hidden : true,
												hideable : false,
												editor : {
													xtype : 'textfield',
													maxLength : 10,
													selectOnFocus : true
												},
												minWidth : 55
											},
											{
												text : "Cl/Prod Job Number",
												dataIndex : 'clientProductionJobNumberId',
												reference : 'cpjnColumn',
//												flex : 1,
												align : 'left',
												//hidden : true,
												hideable : false,
												renderer : 'clientProdJobNumberRenderer',
												editor : {
													xtype : 'combo',
													selectOnFocus : true,
													bind : {
														store : '{clientProductionJobNumberComboList}'
													},
													listConfig : {
														minWidth : 300
													},
													valueField : 'clientProductionJobNumberId',
													displayField : 'productionJobNumberDescription',
													queryMode : 'local'
												},
												minWidth : 115
											},
											{
												xtype : 'checkcolumn',
												text : 'Halfday',
												dataIndex : 'isHalfDay',
												reference : 'halfDayColumn',
//												flex : 1,
												align : 'center',
												minWidth : 80
											},
											{
												text : 'Work Status',
												dataIndex : 'workStatusDescription',
												reference : 'workStatusColumn',
//												flex : 1,
												align : 'center',
												//renderer : 'workStatusRenderer',
												hideable : false,
												editor : {
													xtype : 'combo',
													selectOnFocus : true,
													listConfig : {
														minWidth : 300
													},
													bind : {
														store : '{workStatusComboList}'
													},
													valueField : 'workStatusDescription',
													displayField : 'workStatusDescription',
													queryMode : 'local'
												},
												minWidth : 90
											},
											{
												xtype : 'checkcolumn',
												text : 'On Prod',
												dataIndex : 'isProduction',
												reference : 'onProductionColumn',
//												flex : 1,
												align : 'center',
												//hidden : true,
												hideable : false,
												width : 70
											},
											{
												text : 'Work Zone',
												dataIndex : 'workZone',
												reference : 'workZoneColumn',
//												flex : 1,
												align : 'center',
												//hidden : true,
												hideable : false,
												editor : {
													xtype : 'combo',
													selectOnFocus : true,
													bind : {
														store : '{workZoneComboList}'
													},
													listConfig : {
														minWidth : 300
													},
													valueField : 'workZone',
													displayField : 'workZone',
													queryMode : 'local'
												},
												minWidth : 90
											},
											{
												text : 'Trv. St.',
												dataIndex : 'travelToLeave',
												reference : 'travelToLeaveColumn',
												renderer : 'renderFloatValue',
//												flex : 1,
												align : 'right',
												//hidden : true,
												hideable : false,
												editor : {
													xtype : 'numberfield',
													selectOnFocus : true,
													maxValue :  24,
													minValue : 0, //prevents negative numbers
												    // Remove spinner buttons, and arrow key and mouse wheel listeners
												    hideTrigger : true,
												    keyNavEnabled : false,
												    mouseWheelEnabled : false
												},
												width : 80
											},
											{
												text : 'Trv. End',
												dataIndex : 'travelToArrive',
												reference : 'travelToArriveColumn',
												renderer : 'renderFloatValue',
//												flex : 1,
												align : 'right',
												//hidden : true,
												hideable : false,
												editor : {
													xtype : 'numberfield',
													selectOnFocus : true,
													maxValue :  24,
													minValue : 0, //prevents negative numbers
												    // Remove spinner buttons, and arrow key and mouse wheel listeners
												    hideTrigger : true,
												    keyNavEnabled : false,
												    mouseWheelEnabled : false
												},
												width : 80
											},
											{
												text : 'Mkup In',
												dataIndex : 'sagMakeUpWardToIn',
												reference : 'sagMakeUpWardToInColumn',
												renderer : 'renderFloatValue',
//												flex : 1,
												align : 'right',
												//hidden : true,
												hideable : false,
												editor : {
													xtype : 'numberfield',
													selectOnFocus : true,
													maxValue :  24,
													minValue : 0, //prevents negative numbers
												    // Remove spinner buttons, and arrow key and mouse wheel listeners
												    hideTrigger : true,
												    keyNavEnabled : false,
												    mouseWheelEnabled : false
												},
												width : 80
											},
											{
												text : 'Mkup Out',
												dataIndex : 'sagMakeUpWardToOut',
												reference : 'sagMakeUpWardToOutColumn',
												renderer : 'renderFloatValue',
//												flex : 1,
												align : 'right',
												//hidden : true,
												hideable : false,
												editor : {
													xtype : 'numberfield',
													selectOnFocus : true,
													maxValue :  24,
													minValue : 0, //prevents negative numbers
												    // Remove spinner buttons, and arrow key and mouse wheel listeners
												    hideTrigger : true,
												    keyNavEnabled : false,
												    mouseWheelEnabled : false
												},
												width : 90
											},
											{
												text : "Hotel to Set Time",
												dataIndex : 'unPaidTravelHoursTo',
												reference : 'unPaidTravelHoursToColumn',
												renderer : 'renderFloatValue',
//												flex : 1,
												align : 'right',
												//hidden : true,
												hideable : false,
												editor : {
													xtype : 'customnumberfield',
													selectOnFocus : true,
													maxValue :  99
												},
												width : 100
											},
											{
												text : 'Time In',
												dataIndex : 'timeIn',
//												flex : 1,
												align : 'right',
												//hidden : true,
												hideable : false,
												reference : 'timeInColumn',
												renderer : 'renderPunchTimes',
												editor : {
													xtype : 'customnumberfield',
													selectOnFocus : true,
													maxValue :  24,
													minValue : 0, //prevents negative numbers
												    // Remove spinner buttons, and arrow key and mouse wheel listeners
												    hideTrigger : true,
												    keyNavEnabled : false,
												    mouseWheelEnabled : false
												},
												width : 80
											},
											{
												xtype : 'checkcolumn',
												reference : 'ndbColumn',
												text : 'NDB',
												dataIndex : 'isNdb',
//												flex : 1,
												align : 'center',
												hideable : false,
												width : 50
											},
											{
												text : 'NDB Out',
												dataIndex : 'ndbTimeOut',
												renderer : 'renderFloatValue',
//												flex : 1,
												align : 'right',
												reference : 'ndbTimeOutColumn',
												hideable : false,
												editor : {
													xtype : 'customnumberfield',
													selectOnFocus : true,
													maxValue :  36
												},
												width : 90
											},
											{
												text : 'NDB In',
												dataIndex : 'ndbTimeIn',
												renderer : 'renderFloatValue',
//												flex : 1,
												align : 'right',
												reference : 'ndbTimeInColumn',
												hideable : false,
												editor : {
													xtype : 'customnumberfield',
													selectOnFocus : true,
													maxValue :  36
												},
												width : 90
											},
											{
												xtype : 'checkcolumn',
												text : 'Meal 1 Grace',
												dataIndex : 'isApplyGracePeriod1',
												reference : 'meal1GraceColumn',
//												flex : 1,
												align : 'center',
												//hidden : true,
												hideable : false,
												width : 90
											},
											{
												text : 'Meal1 Out',
												dataIndex : 'meal1TimeOut',
												reference : 'meal1TimeOutColumn',
//												flex : 1,
												align : 'right',
												renderer : 'renderPunchTimes',
												hideable : false,
												editor : {
													xtype : 'customnumberfield',
													selectOnFocus : true,
													maxValue :  99
												},
												width : 95
											},
											{
												text : 'Meal1 In',
												dataIndex : 'meal1TimeIn',
												reference : 'meal1TimeInColumn',
//												flex : 1,
												align : 'right',
												renderer : 'renderPunchTimes',
												hideable : false,
												editor : {
													xtype : 'customnumberfield',
													selectOnFocus : true,
													maxValue :  99
												},
												width : 90
											},
											{
												xtype : 'checkcolumn',
												text : 'Walking',
												dataIndex : 'isWalkingMeal1',
//												flex : 1,
												align : 'center',
												reference : 'walkingMeal1Column',
												width : 90
											},
											{
												xtype : 'checkcolumn',
												text : 'Meal 2 Grace',
												dataIndex : 'isApplyGracePeriod2',
												reference : 'meal2GraceColumn',
//												flex : 1,
												align : 'center',
												width : 90
											},
											{
												text : "Meal2 Out",
												dataIndex : 'meal2TimeOut',
												renderer : 'renderFloatValue',
//												flex : 1,
												align : 'right',
												reference : 'meal2TimeOutColumn',
												editor : {
													xtype : 'customnumberfield',
													selectOnFocus : true,
													maxValue :  99
												},
												width : 80
											},
											{
												text : "Meal2 In",
												dataIndex : 'meal2TimeIn',
												reference : 'meal2TimeInColumn',
												renderer : 'renderFloatValue',
//												flex : 1,
												align : 'right',
												editor : {
													xtype : 'customnumberfield',
													selectOnFocus : true,
													maxValue :  99
												},
												width : 80
											},
											{
												xtype : 'checkcolumn',
												text : 'Walking',
												dataIndex : 'isWalkingMeal2',
												reference : 'meal2WalkingColumn',
//												flex : 1,
												align : 'center',
												width : 80
											},
											{
												xtype : 'checkcolumn',
												text : 'Wrap Grace',
												dataIndex : 'isApplyWrapPeriod',
												reference : 'wrapGraceColumn',
//												flex : 1,
												align : 'center',
												width : 80
											},
											
											{
												text : "Teamster Set Dismissal",
												dataIndex : 'timeSetDismissal',
												reference : 'setDismissalColumn',
												renderer : 'renderFloatValue',
//												flex : 1,
												align : 'right',
												editor : {
													xtype : 'customnumberfield',
													selectOnFocus : true,
													maxValue :  99
												},
												minWidth : 150
											},
											
											{
												text : "Time Out",
												dataIndex : 'timeOut',
//												flex : 1,
												align : 'right',
												reference : 'timeOutColumn',
												renderer : 'renderPunchTimes',
												editor : {
													xtype : 'customnumberfield',
													selectOnFocus : true,
													maxValue :  99
												},
												width : 60
											},
											{
												text : "High Hours",
												dataIndex : 'venueHighHours',
												reference : 'venueHighHoursColumn',
												renderer : 'renderFloatValue',
//												flex : 1,
												align : 'right',
												editor : {
													xtype : 'customnumberfield',
													selectOnFocus : true,
													decimalPrecision : 2,
													maxValue :  99
												},
												minWidth : 80
											},
											{
												text : "High Maint. Hours",
												dataIndex : 'venueHighMaintenance',
												reference : 'venueHighMaintenanceColumn',
												renderer : 'renderFloatValue',
//												flex : 1,
												align : 'right',
												editor : {
													xtype : 'customnumberfield',
													selectOnFocus : true,
													decimalPrecision : 2,
													maxValue :  99
												},
												minWidth : 125
											},
											{
												text : "Construction Hours",
												dataIndex : 'venueConstructHours',
												reference : 'venueConstructHoursColumn',
												renderer : 'renderFloatValue',
//												flex : 1,
												align : 'right',
												editor : {
													xtype : 'customnumberfield',
													selectOnFocus : true,
													decimalPrecision : 2,
													maxValue :  99
												},
												minWidth : 125
											},
											{
												text : "Construction Maint.",
												dataIndex : 'venueConstructMaintenance',
												reference : 'venueConstructMaintenanceColumn',
												renderer : 'renderFloatValue',
//												flex : 1,
												align : 'right',
												editor : {
													xtype : 'customnumberfield',
													selectOnFocus : true,
													decimalPrecision : 2,
													maxValue :  99
												},
												minWidth : 125
											},
											{
												text : "Rigging Hours",
												dataIndex : 'venueRiggingHours',
												reference : 'venueRiggingHoursColumn',
												renderer : 'renderFloatValue',
//												flex : 1,
												align : 'right',
												editor : {
													xtype : 'customnumberfield',
													selectOnFocus : true,
													decimalPrecision : 2,
													maxValue :  99
												},
												minWidth : 125
											},
											{
												text : "Rigging Maint.",
												dataIndex : 'venueRiggingMaintenance',
												reference : 'venueRiggingMaintenanceColumn',
												renderer : 'renderFloatValue',
//												flex : 1,
												align : 'right',
												editor : {
													xtype : 'customnumberfield',
													selectOnFocus : true,
													decimalPrecision : 2,
													maxValue :  99
												},
												minWidth : 125
											},
											{
												text : "Base Maint 1X Hours",
												dataIndex : 'venueBaseMaintenance100',
												reference : 'venueBaseMaintenance100Column',
												renderer : 'renderFloatValue',
//												flex : 1,
												align : 'right',
												editor : {
													xtype : 'customnumberfield',
													selectOnFocus : true,
													decimalPrecision : 2,
													maxValue :  99
												},
												minWidth : 125
											},
											{
												text : "Base Maint 1.5X Hours",
												dataIndex : 'venueBaseMaintenance150',
												reference : 'venueBaseMaintenance150Column',
												renderer : 'renderFloatValue',
//												flex : 1,
												align : 'right',
												//hidden : true,
												hideable : false,
												editor : {
													xtype : 'customnumberfield',
													selectOnFocus : true,
													decimalPrecision : 2,
													maxValue :  99
												},
												minWidth : 125
											},
											{
												text : "Base Maint 2X Hours",
												dataIndex : 'venueBaseMaintenance200',
												reference : 'venueBaseMaintenance200Column',
												renderer : 'renderFloatValue',
//												flex : 1,
												align : 'right',
												renderer : 'renderFloatValue',
												editor : {
													xtype : 'customnumberfield',
													selectOnFocus : true,
													decimalPrecision : 2,
													maxValue :  99
												},
												minWidth : 125
											},
											{
												text : "Loading 1X Hours",
												dataIndex : 'venueLoading100',
												reference : 'venueLoading100Column',
												renderer : 'renderFloatValue',
//												flex : 1,
												align : 'right',
												renderer : 'renderFloatValue',
												editor : {
													xtype : 'customnumberfield',
													selectOnFocus : true,
													decimalPrecision : 2,
													maxValue :  99
												},
												minWidth : 125
											},
											{
												text : "Loading 1.5X Hours",
												dataIndex : 'venueLoading150',
												reference : 'venueLoading150Column',
												renderer : 'renderFloatValue',
//												flex : 1,
												align : 'right',
												editor : {
													xtype : 'customnumberfield',
													selectOnFocus : true,
													decimalPrecision : 2,
													maxValue :  99
												},
												minWidth : 125
											},
											{
												text : "Loading 2X Hours",
												dataIndex : 'venueLoading200',
												reference : 'venueLoading200Column',
												renderer : 'renderFloatValue',
//												flex : 1,
												align : 'right',
												editor : {
													xtype : 'customnumberfield',
													selectOnFocus : true,
													decimalPrecision : 2,
													maxValue :  99
												},
												minWidth : 125
											},
											{
												xtype : 'checkcolumn',
												text : 'Loading Meal Paid',
												renderer : 'renderFloatValue',
												dataIndex : 'isVenueMealPaid',
												reference : 'isVenueMealPaidColumn',
//												flex : 1,
												align : 'center',
												minWidth : 130
											},
											{
												text : "Set to Hotel Time",
												dataIndex : 'unPaidTravelHoursFrom',
												reference : 'unPaidTravelHoursFromColumn',
												renderer : 'renderFloatValue',
//												flex : 1,
												align : 'right',
												editor : {
													xtype : 'customnumberfield',
													selectOnFocus : true,
													maxValue :  99
												},
												minWidth : 130
											},
											{
												text : "Mkup In",
												dataIndex : 'sagMakeUpWardFromIn',
												reference : 'sagMakeUpWardFromInColumn',
												renderer : 'renderFloatValue',
//												flex : 1,
												align : 'right',
												editor : {
													xtype : 'customnumberfield',
													selectOnFocus : true,
													maxValue :  99
												},
												width : 80
											},
											{
												text : "Mkup Out",
												dataIndex : 'sagMakeUpWardFromOut',
												reference : 'sagMakeUpWardFromOutColumn',
												renderer : 'renderFloatValue',
//												flex : 1,
												align : 'right',
												editor : {
													xtype : 'customnumberfield',
													selectOnFocus : true,
													maxValue :  99
												},
												width : 90
											},
											
											{
												text : "Trv. St.",
												dataIndex : 'travelFromLeave',
												reference : 'travelFromLeaveColumn',
												renderer : 'renderFloatValue',
//												flex : 1,
												align : 'right',
												editor : {
													xtype : 'customnumberfield',
													selectOnFocus : true,
													maxValue :  99
												},
												width : 80
											},
											{
												text : "Trv. End",
												dataIndex : 'travelFromArrive',
												reference : 'travelFromArriveColumn',
												renderer : 'renderFloatValue',
//												flex : 1,
												align : 'right',
												editor : {
													xtype : 'customnumberfield',
													selectOnFocus : true,
													maxValue :  99
												},
												width : 80
											},
											{
												xtype : 'checkcolumn',
												text : 'Wet',
												dataIndex : 'isWet',
												reference : 'wetColumn',
//												flex : 1,
												align : 'center',
												width : 50
											},
											{
												xtype : 'checkcolumn',
												text : 'Smoke',
												reference : 'smokeColumn',
												dataIndex : 'isSmoke',
//												flex : 1,
												align : 'center',
												width : 50
											},
											{
												xtype : 'checkcolumn',
												text : 'Dust',
												reference : 'dustColumn',
												dataIndex : 'isDust',
//												flex : 1,
												align : 'center',
												width : 50
											},
											{	xtype : 'checkcolumn',
												text : 'Snow',
												reference : 'snowColumn',
												dataIndex : 'isSnow',
//												flex : 1,
												align : 'center',
												width : 50
											},
											{
												xtype : 'checkcolumn',
												text : 'Wig',
												reference : 'wigColumn',
												dataIndex : 'isWig',
//												flex : 1,
												align : 'center',
												width : 50
											},
											{
												xtype : 'checkcolumn',
												text : 'Makeup',
												reference : 'makeUpColumn',
												dataIndex : 'isMakeup',
//												flex : 1,
												align : 'center',
												width : 60
											},
											{
												text : "Bump",
												dataIndex : 'bump',
												reference : 'bumpColumn',
//												flex : 1,
												align : 'right',
												editor : {
													xtype : 'customnumberfield',
													selectOnFocus : true,
													maxLength : 10,
													maxValue :  9999999
												},
												width : 70
											},
											{
												text : "Allowance",
												dataIndex : 'allowance',
												reference : 'allowanceColumn',
//												flex : 1,
												align : 'right',
												editor : {
													xtype : 'customnumberfield',
													selectOnFocus : true,
													maxLength : 10,
													maxValue :  9999999
												},
												width : 90
											},
											{
												text : "Stunt Adj.",
												dataIndex : 'sagStuntAdjustment',
												reference : 'sagStuntAdjustmentColumn',
												renderer : 'renderFloatValue',
//												flex : 1,
												align : 'right',
												editor : {
													xtype : 'customnumberfield',
													selectOnFocus : true,
													maxLength : 10,
													maxValue :  9999999
												},
												width : 90
											},
											{
												text : "Other Adj.",
												dataIndex : 'otherAdjustment',
												reference : 'otherAdjustmentColumn',
												renderer : 'renderFloatValue',
//												flex : 1,
												align : 'right',
												editor : {
													xtype : 'customnumberfield',
													selectOnFocus : true,
													maxLength : 10,
													maxValue :  9999999
												},
												width : 90
											},
											{
												text : "Drive Time",
												dataIndex : 'travelHours',
												renderer : 'renderFloatValue',
//												flex : 1,
												align : 'right',
												reference : 'driveTimeColumn',
												editor : {
													xtype : 'customnumberfield',
													selectOnFocus : true,
													maxValue :  999
												},
												width : 90
											},
											{   text : 'Work Location',
												dataIndex : 'projectLocationId',
												reference : 'workLocationColumn',
//												flex : 1,
												align : 'left',
												renderer : 'workLocationRenderer',
												editor : {
													xtype : 'combo',
													selectOnFocus : true,
													valueField : 'projectLocationId',
													displayField : 'locationCode',
													queryMode : 'local',
													name : 'projectLocationId',
													bind : {
														store : '{workLocationComboList}'
													}
												},
												minWidth : 125
											},
											{   text : 'State',
												dataIndex : 'workState',
												reference : 'workStateColumn',
												hidden : true,
//												flex : 1,
												align : 'left',
												editor : {
													xtype : 'textfield',
													selectOnFocus : true
												},
												width : 80
											},
											{   text : 'Job Title',
												//dataIndex : 'contractUnionScheduleOccupationId',
												dataIndex : 'occupationCode',
												reference : 'jobTitleColumn',
//												flex : 1,
												align : 'left',
												renderer : 'jobTitleRenderer',
												editor : {
													xtype : 'combo',
													selectOnFocus : true,
													bind : {
														store : '{timecardDayJobTitleComboList}'//(Helper.getClientType() == 'COMMERCIAL' ? '{jobTitleComboList}' : '{timecardProjectEmployeeOccupationComboList}')
													},
													listConfig : {
														minWidth : 300
													},
													valueField : 'occupationCode',
													displayField : 'jobTitle',
													queryMode : 'local'
												},
												minWidth : 100
											},
											{
												text : "Job 1X Hours",
												dataIndex : 'job100',
												reference : 'job100Column',
												renderer : 'renderFloatValue',
//												flex : 1,
												align : 'right',
												editor : {
													xtype : 'customnumberfield',
													selectOnFocus : true,
													decimalPrecision : 2,
													maxValue :  99
												},
												minWidth : 110
											},
											{
												text : "Job 1.5X Hours",
												dataIndex : 'job150',
												reference : 'job150Column',
												renderer : 'renderFloatValue',
//												flex : 1,
												align : 'right',
												editor : {
													xtype : 'customnumberfield',
													selectOnFocus : true,
													decimalPrecision : 2,
													maxValue :  99
												},
												minWidth : 125
											},
											{
												text : "Job 2X Hours",
												dataIndex : 'job200',
												reference : 'job200Column',
												renderer : 'renderFloatValue',
//												flex : 1,
												align : 'right',
												editor : {
													xtype : 'customnumberfield',
													selectOnFocus : true,
													decimalPrecision : 2,
													maxValue :  99
												},
												minWidth : 125
											},
											{
												text : "Scale Rate",
												dataIndex : 'payRate',
												reference : 'scaleRateColumn',
												renderer : 'renderFloatValue',
//												flex : 1,
												align : 'right',
												editor : {
													xtype : 'customnumberfield',
													selectOnFocus : true,
													decimalPrecision : 4,
													maxValue :  1000000
												},
												minWidth : 125
											},
											{
												text : "Neg Rate",
												dataIndex : 'payRate',
												reference : 'negotiateRateColumn',
												renderer : 'renderFloatValue',
//												flex : 1,
												align : 'right',
												editor : {
													xtype : 'customnumberfield',
													selectOnFocus : true,
													decimalPrecision : 6,
													maxValue :  1000000
												},
												minWidth : 100
											},
											{
												text : "Scale OT Rate",
												dataIndex : 'scaleOTRate',
												reference : 'scaleOTRateColumn',
												renderer : 'renderFloatValue',
//												flex : 1,
												align : 'right',
												editor : {
													xtype : 'customnumberfield',
													selectOnFocus : true,
													decimalPrecision : 2,
													maxValue :  1000000
												},
												minWidth : 150
											},
											{
												text : "Guar Hours",
												dataIndex : 'guaranteeHours',
												reference : 'guaranteeHoursColumn',
												renderer : 'renderFloatValue',
//												flex : 1,
												align : 'right',
												editor : {
													xtype : 'customnumberfield',
													selectOnFocus : true,
													decimalPrecision : 2,
													maxValue :  24
												},
												minWidth : 100
											},
											{
												xtype : 'checkcolumn',
												text : 'Waive MP1',
												dataIndex : 'isWaiveMp1',
												reference : 'waiveMp1Column',
//												flex : 1,
												align : 'center',
												minWidth : 100
											},
											{	xtype : 'checkcolumn',
												text : 'Waive MP2',
												reference : 'waiveMp2Column',
												dataIndex : 'isWaiveMp2',
//												flex : 1,
												align : 'center',
												minWidth : 100
											},
											{
												xtype : 'checkcolumn',
												text : 'W. NP',
												dataIndex : 'isWaiveNp',
												reference : 'waiveNPColumn',
//												flex : 1,
												align : 'center',
												minWidth : 90
											},
											{
												xtype : 'checkcolumn',
												text : 'W. 150',
												dataIndex : 'isWaive150',
												reference : 'waive150Column',
//												flex : 1,
												align : 'center',
												minWidth : 90
											},
											{
												text : "Turnaround",
												dataIndex : 'rvHoursOverride',
												reference : 'forceHoursColumn',
												renderer : 'renderFloatValue',
//												flex : 1,
												align : 'right',
												editor : {
													xtype : 'customnumberfield',
													selectOnFocus : true,
													decimalPrecision : 2,
													maxValue :  99
												},
												minWidth : 100
											},
											{
												text : 'Turnaround',
												dataIndex : 'rvHours',
												reference : 'forceColumn',
//												flex : 1,
												align : 'center',
												renderer : function(value, metaData) {
													console.log(value);
													if (value != undefined && value > 0) {
														return "<bold><span style='color:red;'> Y </span></bold>";
													}
												},
												width : 90
											},
											{
												text : 'Sick/Vacation',
												dataIndex : 'sickOrVacation',
												reference : 'sickOrVacationColumn',
//												flex : 1,
												align : 'center',
												renderer : 'comboValueRenderer',
												editor : {
													xtype : 'combo',
													selectOnFocus : true,
													bind : {
														store : '{sickOrVacationComboList}'
													},
													listConfig : {
														minWidth : 300
													},
													valueField : 'sickOrVacation',
													displayField : 'description',
													queryMode : 'local'
												},
												minWidth : 125
											},
											{
												text : "Hours",
												dataIndex : 'sickOrVacationHours',
												reference : 'sickOrVacationHoursColumn',
//												flex : 1,
												align : 'right',
												renderer : 'renderFloatValue',
												editor : {
													xtype : 'customnumberfield',
													selectOnFocus : true,
													minValue : 0,
													maxValue :  8
												},
												width : 60
											}
											]
									    },
										layout : 'fit',
										margin : '1 2 1 2',
									    dockedItems: [{
									        xtype: 'toolbar',
									       // enableOverflow : true,
									        dock: 'top',
									        reference : 'gridButtons',
									        items: [
									         
									         /*{
												xtype : 'button',
												text : 'Halfday',
												reference : 'halfdayButton',
												enableToggle : true,
												tooltip : "Click this button to pay a half day.  *Please note that for the majority of commercial union contracts half days are not permitted and 8 hours at scale is the minimum that can be paid.",
												listeners : {
													toggle : 'showHideHalfdayColumns'
												}
											},{
												xtype : 'button',
												text : 'Ded 2nd Meal',
												reference : 'meal2DeductionButton',
												enableToggle : true,
												tooltip : "Click this button to add 2nd Meal in and out times that are to be DEDUCTED from hours paid.",
												listeners : {
													toggle : 'showHideMeal2Columns'
												}
											},{
												xtype : 'button',
												text : 'Drive Time',
												enableToggle : true,
												tooltip : "Click this button to add drive time that is to be paid at STRAIGHT TIME (usually used when a job is 'out of the zone').  The value for this field should be the  TOTAL drive time for the day to be paid at straight time.  *Please note this field should NOT be used when a location is considered to be distant/overnight.",
												reference : 'hideDriveTimeButton',
												listeners : {
													toggle : 'showHideTravelColumns'
												}
											},{
												xtype : 'button',
												text : 'Unpaid Travel',
												reference : 'unpaidTravelButton',
												tooltip : "Click this button to indicate the amount of time to be deducted for travel to/from hotel to/from set on a DISTANT location under the CPA.  *Please note the maximum deductible travel time is 1 hour total per day.  If you enter more than I hour on any given day, the maximum that will be deducted is 1 hour starting from the 1st part of the day.  Use hotel departure and arrival for your 'Time In' and 'Out'.  You must enter time both at the beginning and end of the day.",
												enableToggle : true,
												listeners : {
													toggle : 'showHideUnpaidTravelColumns'
												}
											},{
												xtype : 'button',
												text : "Add'l Job Title",
												reference : 'addJobTitleButton',
												tooltip : "Click this button to change an employee's job title within the same union and/or rate for the day.  To change an employee's job title AND union, open a separate   *Please note two different unions for the same employee cannot be paid on the same",
												enableToggle : true,
												listeners : {
													toggle : 'showHideOccupationColumns'
												}
											},{
												xtype : 'button',
												text : "Add'l Work Locs",
												reference : 'addWorkLocationButton',
												tooltip : "Click this button to change the location on any given day for an employee.  If a location is not indicated on a day, the day's location will default from the timecard header.  *Please note the only locations that will be available for selection will be those that have been indicated as locations for the project by the production company administrator of CAPSPay.  If you require an additional location to be added please speak to the company administrator.",
												enableToggle : true,
												listeners : {
													toggle : 'showHideLocationColumns'
												}
											},{
												xtype : 'button',
												text : 'Status',
												enableToggle : true,
												reference : 'workStatusButton',
												listeners : {
													toggle : 'showHideStatusColumns'
												}
											},{
												xtype : 'button',
												text : 'On Prod',
												reference : 'onProdButton',
												enableToggle : true,
												listeners : {
													toggle : 'showHideOnProdColumns'
												}
											},{
												xtype : 'button',
												text : 'Work Zone ',
												reference : 'workZoneButton',
												enableToggle : true,
												listeners : {
													toggle : 'showHideWorkZoneColumns'
												}
											},{
												xtype : 'button',
												text : 'NDB',
												reference : 'ndbButton',
												enableToggle : true,
												listeners : {
													toggle : 'showHideNDBColumns'
												}
											},{
												xtype : 'button',
												text : 'Grace',
												reference : 'graceButton',
												tooltip : "Click this button if you would like to indicate 'grace' was called for the first meal or at wrap for any given day.",
												enableToggle : true,
												listeners : {
													toggle : 'showHideMeal1GraceColumns'
												}
											},{
												xtype : 'button',
												text : 'Walking',
												reference : 'walkingButton',
												tooltip : 'Click this button to indicate when a walking meal was provided to an employee for any given day.',
												enableToggle : true,
												listeners : {
													toggle : 'showHideMeal1WalkingColumn'
												}
											},{
												xtype : 'button',
												text : 'MP',
												enableToggle : true,
												reference : 'mealPenaltyButton',
												listeners : {
													toggle : 'showHideMPColumns'
												}
											},{
												xtype : 'button',
												text : 'Travel Times',
												reference : 'travelTimeButton',
												enableToggle : true,
												listeners : {
													toggle : 'showHideTravelTimeColumns'
												}
											},{
												xtype : 'button',
												text : 'Keys',
												enableToggle : true,
												reference : 'trackingKeysButton',
												listeners : {
													toggle : 'showHideTrackingKeysColumns'
												}
											},{
												xtype : 'button',
												text : 'Days',
												reference : 'consecutiveDaysButton',
												enableToggle : true,
												listeners : {
													toggle : 'showHideConsecdayColumns'
												}
											},{
												xtype : 'button',
												text : 'Make Up',
												reference : 'makeUpButton',
												enableToggle : true,
												listeners : {
													toggle : 'showHideMakeUpColumns'
												}
											},{
												xtype : 'button',
												text : 'SAG Cbs',
												reference : 'sagCheckBoxButton',
												enableToggle : true,
												listeners : {
													toggle : 'showHideSagCheckBoxes'
												}
											},{
												xtype : 'button',
												text : 'CPJN',
												reference : 'cpjnButton',
												enableToggle : true,
												listeners : {
													toggle : 'showHideClientProdJobNumColumns'
												}
											},{
												xtype : 'button',
												text : 'Maintenance',
												reference : 'venueMaintenanceButton',
												enableToggle : true,
												listeners : {
													toggle : 'onMaintenanceBtnClick'
												}
											},{
												xtype : 'button',
												text : 'Truck Loading',
												reference : 'venueLoadingButton',
												enableToggle : true,
												listeners : {
													toggle : 'showHideVenueLoadingColumns'
												}
											},{
												xtype : 'button',
												text : 'Job Title',
												reference : 'jobTitleButton',
												tooltip : "Click this button to change an employee's job title within the same union and/or rate for the day.  To change an employee's job title AND union, open a separate   *Please note two different unions for the same employee cannot be paid on the same",
												enableToggle : true,
												listeners : {
													toggle : 'showHideOccupationColumns'
												}
											},{
												xtype : 'button',
												text : 'Day Split',
												reference : 'daySplitButton',
												enableToggle : true,
												tooltip : "Click this button to split hours between the employee's regular job and temporary position.",
												listeners : {
													toggle : 'showHideDaySplitColumns'
												}
											},{
												xtype : 'button',
												text : "Add'l Work Locs",
												reference : 'additionalWorkLocationButton',
												enableToggle : true,
												tooltip : "Multiple locations can now be paid on one   Click this button to change the location on any given day for an employee.  If a location is not indicated on a day, the day's location will default from the timecard header.  *Please note the only locations that will be available for selection will be those that have been indicated as locations for the project by the production company administrator of CAPSPay.  If you require an additional location to be added please speak to the company administrator.",
												listeners : {
													toggle : 'showHideLocationColumns'
												}
											}
											*/
											
											
											
											]
									 }, {
									        xtype: 'toolbar',
									       // enableOverflow : true,
									        dock: 'bottom',
									        layout : {
									        	type : 'vbox',
									        	align : 'stretch'
									        },
									        items : [{
									        	//navigation buttons
									        	xtype : 'toolbar',
									        	//enableOverflow : true,
									        	flex : 1,
									        	items: [ {
											        xtype : 'label'	,
											        reference : 'arrowPrev',
											        text : '<<'
										        },
												{
													xtype : 'button',
													text : 'First',
													reference : 'firstButton',
													tooltip : 'Get first Pay Card in Batch',
													handler : 'onFirstBtnClick'
												},{
													xtype : 'button',
													text : 'Prev',
													tooltip : 'Get previous Pay Card in Batch',
													reference : 'prevButton',
													handler : 'onPrevBtnClick'
												},{
													xtype : 'button',
													text : '< Flagged',
													tooltip : "Get previous 'Flagged' Time Card in Batch",
													reference : 'backFlaggedButton',
													handler : 'onPrevFlaggedBtnClick'
												},{
													xtype : 'button',
													text : '< No TC',
													tooltip : "Get previous 'un-saved' Time Card in Batch",
													reference : 'backNoTimecardButton',
													handler : 'onPrevNoTimecardBtnClick'
												},{
													xtype : 'checkbox',
													labelWidth : 50,
													width : 80,
													labelSeparator : '',
													reference : 'flaggedCheckBox',
													disabled : true,
													fieldLabel : 'Flagged'
												},{
													xtype : 'checkbox',
													labelWidth : 90,
													width : 120,
													labelSeparator : '',
													reference : 'retainColumnCheckBox',
													fieldLabel : 'Retain Columns'
												},
												{
													xtype : 'button',
													text : 'No TC >',
													tooltip : "Get next 'un-saved' Time Card in Batch",
													reference : 'forwardNoTimecardButton',
													handler : 'onNextNoTimecardBtnClick'
												},
												{
													xtype : 'button',
													text : 'Flagged >',
													reference : 'forwardFlaggedButton',
													tooltip : "Get next 'Flagged' Time Card in Batch",
													//hidden : (sessionStorage.getItem("tc_forceNoFringeCalculation") == "1" ? false : true),
													handler : 'onNextFlaggedBtnClick'
												},
												{
													xtype : 'button',
													text : 'Next',
													reference : 'nextButton',
													tooltip : "Get next Pay Card in Batch",
													//hidden : (sessionStorage.getItem("tc_forceNoFringeCalculation") == "1" ? false : true),
													handler : 'onNextBtnClick'
												},
												{
													xtype : 'button',
													text : 'Last',
													tooltip : "Get last Pay Card in Batch",
													reference : 'lastButton',
													handler : 'onLastBtnClick'
												},
												{
													xtype : 'label',
													reference : 'arrowNext',
													text : '>>'
												},
												{
													xtype : 'button',
													text : 'Save TK',
													reference : 'saveTKButton',
													handler : 'onSaveTkBtnClick'
												},
												{
													xtype : 'button',
													enableToggle : true,
													text : 'Allocations Print',
													reference : 'allocationPrintButton',
													handler : 'onAllocationPrintBtnClick'
												}]
									        },{
									        	// features button
									        	xtype : 'toolbar',
									        	//enableOverflow : true,
									        	items: [ {
											        xtype : 'button'	,
											        text : 'Print',
											        reference : 'printButton',
											        handler : 'onPrintBtnClick'
										        },
												{
													xtype : 'button',
													text : 'Compute+Save',
													reference : 'computeAndSaveButton',
													handler : 'onComputeAndSaveClick'
												},{
													xtype : 'button',
													text : 'Reimbursements',
													reference : 'reimbersementButton',
													handler : 'onReimbursementsBtnClick'
												},{
													xtype : 'button',
													text : 'Refresh',
													reference : 'refreshButton',
													handler : 'onRefreshBtnClick'
												},{
													xtype : 'button',
													text : 'Save Only',
													reference : 'saveOnlyButton',
													handler : 'onSaveOnlyBtnClick'
												},{
													xtype : 'button',
													text : 'Totals',
													reference : 'totalsButton',
													handler : 'onTotalsBtnClick'
												},{
													xtype : 'button',
													text : 'Details',
													reference : 'detailsButton',
													handler : 'onDetailsBtnClick'
												},
												{
													xtype : 'button',
													text : 'Rules',
													reference : 'rulesButton',
													handler : 'onRulesBtnClick'
												},
												{
													xtype : 'button',
													text : 'Override',
													reference : 'overrideButton',
													handler : 'onOverrideBtnClick'
												},
												/*{
													xtype : 'button',
													text : 'Split %',
													handler : 'onSplitPercentBtnClick'
												},
												{
													xtype : 'button',
													text : 'Split Units',
													handler : 'onSplitUnitsBtnClick'
												},*/
												{
													xtype : 'button',
													text : 'Fringes',
													reference : 'fringesButton',
													handler : 'onFringesBtnClick'
												},
												{
													xtype : 'button',
													text : 'Recalc Fringes',
													reference : 'recalculateFringeButton',
													handler : 'onRecalcFringesBtnClick'
												},
												{
													xtype : 'button',
													text : 'Deductions',
													reference : 'deductionButton',
													handler : 'onDeductionsBtnClick'
												},{
													xtype : 'button',
													text : 'Allocations',
													reference : 'allocationButton',
													handler : 'onAllocationsBtnClick'
												},
												{
													xtype : 'button',
													text : 'Sick/Vacation',
													enableToggle : true,
													reference : 'sickVacationButton',
													handler : 'onSickVacationBtnClick'
												},
												{
													xtype : 'button',
													text : 'Help',
													reference : 'venueHelpButton',
													handler : 'onHelpBtnClick'
												}]
									        },{
									        	// Notes
									        	xtype : 'toolbar',
									        	//enableOverflow : true,
									        	items: [ {
											        xtype : 'textarea',
											        width : 600,
											        labelAlign : 'top',
											        labelClsExtra : 'timecardCls',
											        reference : 'notesField',
											        fieldLabel : 'Notes'
										        },{
										        	xtype : 'hiddenfield',
										        	name : 'textId',
										        	reference : 'textIdReference'
												},
												{
													xtype : 'customnumberfield',
													labelClsExtra : 'timecardCls',
													fieldLabel : 'Estimated Gross',
													width : 100,
													labelAlign : 'top',
													decimalPrecision : 2,
													maxValue : 999999999,
													reference : 'estimatedGrossField'
												},{
													xtype : 'customnumberfield',
													fieldLabel : 'Employee Gross',
													labelClsExtra : 'timecardCls',
													width : 100,
													labelAlign : 'top',
													decimalPrecision : 2,
													readOnly : true,
													maxValue : 999999999,
													reference : 'employeeGrossField'
												}]
									        }, {
									        	// Notes
									        	xtype : 'toolbar',
									        	//enableOverflow : true,
									        	items: [{
													xtype : 'button',
													text : 'Duplicate Employee to following week',
													reference : 'duplicateEmployeeToFollowingWeekButton',
													handler : 'onDuplicateEmployeeToFollowingWeekBtnClick'
												},{
													xtype : 'button',
													text : 'Input next timecard',
													reference : 'inputNextTimecardButton',
													handler : 'onInputNextTimecardBtnClick'
												},{
													xtype : 'button',
													text : 'Duplicate Employee & Times to following week',
													reference : 'duplicateEmployeeAndTimesToFollowingWeek',
													handler : 'onDuplicateEmployeeAndTimesToFollowingWeekBtnClick'
												},{
													xtype : 'button',
													text : 'Retain times for next timecard',
													reference : 'retainTimesForNextTimecardButton',
													handler : 'onRetainTimesForNextTimecardBtnClick'
												},
												{
													//Non venue help button
													xtype : 'button',
													text : 'Help',
													reference : 'nonVenueHelpButton',
													handler : 'onHelpBtnClick'
												}]
									        }]
									 //,
									        
									    /*    items: [ {
										        xtype : 'label'	,
										        text : '<<'
									        },
											{
												xtype : 'button',
												text : 'First',
												handler : 'onFirstBtnClick'
											},{
												xtype : 'button',
												text : 'Prev',
												handler : 'onPrevBtnClick'
											},{
												xtype : 'button',
												text : '< Flagged',
												handler : 'onFlaggedBtnClick'
											},{
												xtype : 'button',
												text : '< No TC',
												handler : 'onNoTimecardBtnClick'
											},{
												xtype : 'checkbox',
												labelWidth : 50,
												width : 80,
												labelSeparator : '',
												fieldLabel : 'Flagged'
											},{
												xtype : 'checkbox',
												labelWidth : 90,
												width : 120,
												labelSeparator : '',
												fieldLabel : 'Retain Columns'
											},
											{
												xtype : 'button',
												text : 'No TC >',
												handler : 'onNoTimecardBtnClick'
											},
											{
												xtype : 'button',
												text : 'Flagged >',
												//hidden : (sessionStorage.getItem("tc_forceNoFringeCalculation") == "1" ? false : true),
												handler : 'onFlaggedBtnClick'
											},
											{
												xtype : 'button',
												text : 'Next',
												//hidden : (sessionStorage.getItem("tc_forceNoFringeCalculation") == "1" ? false : true),
												handler : 'onNextBtnClick'
											},
											{
												xtype : 'button',
												text : 'Last',
												handler : 'onLastBtnClick'
											},
											{
												xtype : 'label',
												text : '>>'
											},
											{
												xtype : 'button',
												text : 'Save TK',
												handler : 'onSaveTkBtnClick'
											},
											{
												xtype : 'button',
												enableToggle : true,
												text : 'Allocations Print',
												handler : 'onAllocationPrintBtnClick'
											}]*/
									    }],
									    listeners : {
									    	'beforeedit' : 'beforeTimecardDayEdit',
									    	'itemcontextmenu' : 'onContextMenuClick'
									    }
									} ]
					}]
					
				});
