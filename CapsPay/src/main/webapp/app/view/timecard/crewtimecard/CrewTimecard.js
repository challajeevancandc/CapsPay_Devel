/**
 * crew timecard view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.timecard.crewtimecard.CrewTimecard', {
					extend : 'Ext.panel.Panel',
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
					layout : {
						type : 'vbox',
						align : 'stretch'
					},
					items : [
							{
								//region : 'north', 
								xtype : 'form',
								reference : 'timecardHeaderPanel',
								height : 270,
								margin : '1 2 1 2',
								layout : 'vbox',
								tbar : [{
									xtype : 'combogrid',
									reference : 'eorEmployeeSearchList',
									fieldLabel : 'Eor Employee Search',
									emptyText : "Please enter SSN,Last Name,First Name",
									labelWidth : 130,
									width : 400,
									valueField : 'lastName',
									displayField : 'lastName',
									pageSize : 25,
									queryMode : 'remote',
									triggerAction : 'all',
								    listConfig: {
								    	height: 200,
										minWidth: 700,
										columns : [ {
											text : 'Last Name',
											dataIndex : 'lastName',
											minWidth : 150,
											flex : 1
										}, {
											text : 'First Name',
											dataIndex : 'firstName',
											flex : 1,
											minWidth : 150
										}, {
											text : 'SSN',
											dataIndex : 'ssn',
											flex : 1,
											minWidth : 150
										},  {
											text : 'Employee Type',
											dataIndex : 'employeeType',
											flex : 1,
											minWidth : 150
										},  {
											text : 'State',
											dataIndex : 'state',
											flex : 1,
											minWidth : 150
										},  {
											text : 'Phone',
											dataIndex : 'phone',
											flex : 1,
											minWidth : 150
										} , {
											text : 'Corporation',
											dataIndex : 'corporation',
											flex : 1,
											minWidth : 150
										}]
								      ,
										bind : {
											store : '{eorEmpolyeeSearchList1}'
										},
										listeners : {
											itemclick : 'onEmployeeSelect'
										},
										bbar: [{
									        xtype: 'pagingtoolbar',
									        bind : {
									        	store: '{eorEmpolyeeSearchList1}' // same store GridPanel is using
									        },
									       // dock: 'bottom',
									        displayInfo: true
									    }]
								    },
									reference : 'eorEmployeeSearchCombo'
								},{
									xtype : 'label',
									style : 'font-weight : bold;',
									width : 200,
									labelStyle : 'font-weight : bold;',
									text : 'Project: TEST  Batch: 199626',
									reference : 'projectInfoLbl'
								},'->',{
									xtype : 'label',
									style : 'font-weight : bold;',
									labelStyle : 'font-weight : bold;',
									text : 'Last Computed By: kshahu  On: Tue Dec 15 16:24:51 GMT+530 2015',
									reference : 'computedByInfoLbl'
								}],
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
														xtype : 'displayfield',
														margin : '0 0 0 5',
														fieldLabel : 'EID',
														width : 150,
														value : '606019656',
														name : 'ssn',
														labelClsExtra : 'timecardCls',
														reference : 'ssnField'
													},
													{
														xtype : 'displayfield',
														fieldLabel : 'Last Name',
														value : 'H',
														width : 150,
														name : 'lastName',
														labelClsExtra : 'timecardCls',
														reference : 'lastNameField'
													},
													{
														xtype : 'displayfield',
														fieldLabel : 'First Name',
														value : 'AUDRA',
														width : 150,
														name : 'firstName',
														labelClsExtra : 'timecardCls',
														reference : 'firstNameField'
													},
													{
														xtype : 'displayfield',
														fieldLabel : 'Employee Type',
														value : 'W2',
														width : 150,
														name : 'employeeTypeName',
														labelClsExtra : 'timecardCls',
														reference : 'employeeTypeField'
													},
													{
														xtype : 'displayfield',
														fieldLabel : 'Address',
														width : 300,
														value : '7650 ISABEL DR COTATI CA 94931-4134',
														//hidden : true,
														name : 'fullAddress',
														labelClsExtra : 'timecardCls',
														reference : 'addressField'
													},
													,
													{
														xtype : 'displayfield',
														fieldLabel : 'Corporation Name',
														name : 'corporationName',
														labelClsExtra : 'timecardCls',
														// hidden : true,
														reference : 'corporationNameField'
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
															xtype : 'combo',
															selectOnFocus : true,
															valueField : 'locationId',
															displayField : 'locationCode',
															queryMode : 'local',
															margin : '0 0 0 5',
															//labelWidth : 90,
															forceSelection : true,
															allowBlank : false,
															fieldLabel : 'Work Location',
															reference : 'workLocationCombo',
															name : 'locationId',
															labelClsExtra : 'timecardCls',
															bind : {
																store : '{workLocationComboList}'
															},
															listeners : {
																select : 'onWorkLocationSelect'
															}
														},
														 {
															xtype : 'checkbox',
															margin : '0 0 0 5',
															width : 100,
															labelWidth : 80,
															fieldLabel : 'CWFT Exempt',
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
															//margin : '0 0 0 5',
															//labelWidth : 90,
															fieldLabel : 'Union Local',
															selectOnFocus : true,
															allowBlank : false,
															forceSelection : true,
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
															xtype : 'combo',
															margin : '0 0 0 5',
															fieldLabel :'Job Title',
															width : 400,
															selectOnFocus : true,
															allowBlank : false,
															forceSelection : true,
															labelClsExtra : 'timecardCls',
															reference : 'jobTitleCombo',
															bind : {
																store : '{jobTitleComboList}'
															},
															listConfig : {
																minWidth : 300
															},
															valueField : 'occupationId',
															displayField : 'description',
															tpl: Ext.create('Ext.XTemplate',
													                  '<tpl for=".">',
													                   '<div class="x-boundlist-item">',
													                     '{occupationCode} - {description}',
													                   '</div>',
													                  '</tpl>'
															),
															queryMode : 'local',
															name : 'occupationId',
															listeners : {
																select : 'onJobTitleSelect'
															}
														},
														{
															xtype : 'combo',
															selectOnFocus : true,
															labelClsExtra : 'timecardCls',
															valueField : 'type',
															displayField : 'type',
															queryMode : 'local',
															margin : '0 0 0 5',
															forceSelection : true,
															allowBlank : false,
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
															displayField : 'productionJobNumber',
															tpl: Ext.create('Ext.XTemplate',
													                  '<tpl for=".">',
													                   '<div class="x-boundlist-item">',
													                     '{productionJobNumber} - {description}',
													                   '</div>',
													                  '</tpl>'
															),
															queryMode : 'local',
															name : 'clientProductionJobNumberId'
														} ]
										}, {
											xtype : 'fieldcontainer',
											margin : '5 5 5 5',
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
															labelStyle : 'visibility : hidden;',
															reference : 'studioDspField',
															value : 'Studio'
													}, {
															xtype : 'customnumberfield',
															fieldLabel :'Neg. Rate',
															width : 80,
															maxValue : 999999999,
															decimalPrecision : 4 ,
															maxLength : 14,
															name : 'negotiateRate',
															reference : 'negotiatedRateField'
													}, {
															xtype : 'combo',
															width : 70,
															fieldLabel : 'Rate Unit',
															selectOnFocus : true,
															allowBlank : false,
															forceSelection : true,
															bind : {
																store : '{rateUnitComboList}'
															},
															valueField : 'rateUnit',
															displayField : 'description',
															queryMode : 'local',
															name : 'rateUnit',
															reference : 'rateUnitCombo'
														},
														{
															xtype : 'customnumberfield',
															fieldLabel :'Guar. Hours',
															maxLength : 5,
															maxValue : 99,
															width : 80,
															decimalPrecision : 4 ,
															name : 'guaranteedHours',
															reference : 'guaranteedHoursField'
														},
														{
															xtype : 'customnumberfield',
															fieldLabel :'Hourly Rate',
															maxLength : 11,
															maxValue : 10000,
															width : 80,
															decimalPrecision : 4 ,
															name : 'hourlyRate',
															reference : 'hourlyRateField'
														},
														{
															xtype : 'checkbox',
															width : 115,
															fieldLabel :'Pay Premium OT',
															name : 'isPayPremiumOT',
															reference : 'payPremiumOTCheckBox',
															inputValue : 1,
															uncheckedValue : 0
														},{
															xtype : 'customnumberfield',
															fieldLabel :'Scale OT Rate',
															maxLength : 9,
															maxValue : 100000,
															width : 100,
															//hidden :true,
															decimalPrecision : 2 ,
															name : 'scaleOTRate',
															reference : 'scaleOTRateField'
														},{
															
															xtype : 'numberfield',
															minValue : 0, //prevents negative numbers
														    // Remove spinner buttons, and arrow key and mouse wheel listeners
														    hideTrigger : true,
														    keyNavEnabled : false,
														    mouseWheelEnabled : false,
															fieldLabel :'Guar. Days',
															maxLength : 5,
															maxValue : 7,
															width : 80,
															//hidden :true,
															decimalPrecision : 0 ,
															name : 'guaranteedDays',
															reference : 'guaranteedDaysField'
														},{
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
															displayField : 'hireLocationCode',
															queryMode : 'local',
															//labelWidth : 90,
															forceSelection : true,
															allowBlank : false,
															fieldLabel : 'Hire Location',
															reference : 'hireLocationCombo',
															name : 'hireLocationId',
															tpl: Ext.create('Ext.XTemplate',
													                  '<tpl for=".">',
													                   '<div class="x-boundlist-item">',
													                     '{hireLocationCode} - {hireLocationName}',
													                   '</div>',
													                  '</tpl>'
															),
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
										
										/*{
											xtype : 'fieldcontainer',
											margin : '5 5 5 5',
											layout : {
												type : 'hbox'
											},
											defaults : {
												labelAlign : 'top',
												labelStyle : 'font-weight : bold;',
												labelSeparator : ""
											},
											items : [{
														xtype : 'displayfield',
														margin : '0 0 0 5',
														fieldLabel : 'Distant'
													},{
														xtype : 'displayfield',
														margin : '0 0 0 5',
														fieldLabel : 'Neg. Rate'
													},{
														xtype : 'displayfield',
														margin : '0 0 0 5',
														fieldLabel : 'Guar. Hours'
													},{
														xtype : 'displayfield',
														margin : '0 0 0 5',
														fieldLabel : 'Hourly Rate'
													},{
														xtype : 'displayfield',
														margin : '0 0 0 5',
														fieldLabel : 'Scale OT Rate'
													},{
														xtype : 'displayfield',
														margin : '0 0 0 5',
														fieldLabel : 'Day Override'
													}]
										}, */
										
										{
											xtype : 'fieldcontainer',
											reference : 'trackingKeysFieldSet',
											//margin : '5 5 5 5',
											layout : {
												type : 'hbox'
											},
											reference : 'trackingKeysSetField',
											defaults : {
												xtype : 'textfield',
												labelAlign : 'top',
												labelStyle : 'font-weight : bold;',
												labelSeparator : "",
												labelClsExtra : 'timecardCls',
												margin : '0 0 0 5',
												style : 'border-color:red',
												width : 80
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
								bind : {
									store : '{timecardDayList}'
								},
								height : 450,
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
							        items : [{
										text : '',
										dataIndex : 'gridDayOfWeek',
										hideable : false,
										width : 60,
										renderer : function (value, metaData) {
											var dayNames = ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"];
											return dayNames[value];
										}
									},
									{
										text : 'Date',
										dataIndex : 'gridDate',
										hideable : false,
										renderer : Ext.util.Format.dateRenderer( 'm/d/y' ),
										width : 100
									},
									{
										text : 'Holiday',
										dataIndex : 'isHoliday',
										reference : 'holidayColumn',
										flex : 1,
										align : 'center',
										//hidden : true,
										hideable : false,
										renderer : function(value, metaData) {
											/*return "<img src=\"js/ext/resources/images/default/menu/"
													+ (value ? "checked.gif" : "unchecked.gif")
													+ "\" align=\"middle\"/>";*/
											return value;
										},
										minWidth : 70
									},
									{
										text : 'Day',
										dataIndex : 'gridDayNumber',
										align : 'right',
										//hidden : true,
										hideable : false,
										editor : {
											xtype : 'numberfield',
											maxValue :  7,
											minValue : 0, //prevents negative numbers
										    // Remove spinner buttons, and arrow key and mouse wheel listeners
										    hideTrigger : true,
										    keyNavEnabled : false,
										    mouseWheelEnabled : false
										},
										width : 60
									},
									{
										text : 'Con',
										dataIndex : 'con',
										align : 'right',
										//hidden : true,
										hideable : false,
										editor : {
											xtype : 'numberfield',
											maxValue :  7,
											minValue : 0, //prevents negative numbers
										    // Remove spinner buttons, and arrow key and mouse wheel listeners
										    hideTrigger : true,
										    keyNavEnabled : false,
										    mouseWheelEnabled : false
										},
										width : 80
									},
									{
										text : "Key 1",
										dataIndex : 'tk1Value',
										flex : 1,
										align : 'left',
										//hidden : true,
										hideable : false,
										editor : {
											xtype : 'textfield',
											selectOnFocus : true
										},
										minWidth : 60
									},
									{
										text : "Key 2",
										dataIndex : 'tk2Value',
										flex : 1,
										align : 'left',
										//hidden : true,
										hideable : false,
										editor : {
											xtype : 'textfield',
											selectOnFocus : true
										},
										minWidth : 60
									},
									{
										text : "Key 3",
										dataIndex : 'tk3Value',
										flex : 1,
										align : 'left',
										//hidden : true,
										hideable : false,
										editor : {
											xtype : 'textfield',
											selectOnFocus : true
										},
										minWidth : 60
									},
									{
										text : "Key 4",
										dataIndex : 'tk4Value',
										flex : 1,
										align : 'left',
										//hidden : true,
										hideable : false,
										editor : {
											xtype : 'textfield',
											selectOnFocus : true
										},
										minWidth : 60
									},
									{
										text : "Key 5",
										dataIndex : 'tk5Value',
										flex : 1,
										align : 'left',
										//hidden : true,
										hideable : false,
										editor : {
											xtype : 'textfield',
											selectOnFocus : true
										},
										minWidth : 60
									},
									{
										text : "Key 6",
										dataIndex : 'tk6Value',
										flex : 1,
										align : 'left',
										//hidden : true,
										hideable : false,
										editor : {
											xtype : 'textfield',
											selectOnFocus : true
										},
										minWidth : 60
									},
									{
										text : "Key 7",
										dataIndex : 'tk7Value',
										flex : 1,
										align : 'left',
										//hidden : true,
										hideable : false,
										editor : {
											xtype : 'textfield',
											selectOnFocus : true
										},
										minWidth : 60
									},
									{
										text : "Key 8",
										dataIndex : 'tk8Value',
										flex : 1,
										align : 'left',
										//hidden : true,
										hideable : false,
										editor : {
											xtype : 'textfield',
											selectOnFocus : true
										},
										minWidth : 60
									},
									{
										text : "Key 9",
										dataIndex : 'tk9Value',
										flex : 1,
										align : 'left',
										//hidden : true,
										hideable : false,
										editor : {
											xtype : 'textfield',
											selectOnFocus : true
										},
										minWidth : 60
									},
									{
										text : "Key 10",
										dataIndex : 'tk10Value',
										flex : 1,
										align : 'left',
										//hidden : true,
										hideable : false,
										editor : {
											xtype : 'textfield',
											selectOnFocus : true
										},
										minWidth : 60
									},
									{
										text : "Cl/Prod Job Number",
										dataIndex : 'clientProductionJobNumberId',
										flex : 1,
										align : 'left',
										//hidden : true,
										hideable : false,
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
											displayField : 'productionJobNumber',
											tpl: Ext.create('Ext.XTemplate',
									                  '<tpl for=".">',
									                   '<div class="x-boundlist-item">',
									                     '{productionJobNumber} - {description}',
									                   '</div>',
									                  '</tpl>'
											),
											queryMode : 'local'
										},
										minWidth : 125
									},
									{
										xtype : 'checkcolumn',
										text : 'Halfday',
										dataIndex : 'isHalfDay',
										reference : 'halfDayColumn',
										flex : 1,
										align : 'center',
										//hidden : true,
										hideable : false,
										/*,
										editor : {
											xtype : 'checkcolumn'
										},*/
										minWidth : 100
									},
									{
										text : 'Work Status',
										dataIndex : 'workStatus',
										flex : 1,
										align : 'center',
										//hidden : true,
										hideable : false,
										editor : {
											xtype : 'combo',
											selectOnFocus : true,
											bind : {
												store : '{workStatusComboList}'
											},
											valueField : 'workStatus',//'workStatusId',
											displayField : 'workStatusDescription',
											tpl: Ext.create('Ext.XTemplate',
									                  '<tpl for=".">',
									                   '<div class="x-boundlist-item">',
									                     '{workStatus} - {workStatusDescription}',
									                   '</div>',
									                  '</tpl>'
											),
											queryMode : 'local'
										},
										minWidth : 100
									},
									{
										xtype : 'checkcolumn',
										text : 'On Production',
										dataIndex : 'isOnProd',
										flex : 1,
										align : 'center',
										//hidden : true,
										hideable : false,
										/*editor : {
											xtype : 'checkcolumn'
										},*/
										minWidth : 125
									},
									{
										text : 'Work Zone',
										dataIndex : 'workZone',
										flex : 1,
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
											displayField : 'workZoneDescription',
											tpl: Ext.create('Ext.XTemplate',
									                  '<tpl for=".">',
									                   '<div class="x-boundlist-item">',
									                     '{workZone} - {workZoneDescription}',
									                   '</div>',
									                  '</tpl>'
											),
											queryMode : 'local',
											name : 'workZoneId'
										},
										minWidth : 100
									},
									{
										text : 'Trv. St.',
										dataIndex : 'isTravelToLeave',
										flex : 1,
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
										minWidth : 100
									},
									{
										text : 'Trv. End',
										dataIndex : 'isTravelToArrive',
										flex : 1,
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
										minWidth : 100
									},
									{
										text : 'Mkup In',
										dataIndex : 'sagMakeUpWardToIn',
										flex : 1,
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
										minWidth : 100
									},
									{
										text : 'Mkup Out',
										dataIndex : 'sagMakeUpWardToOut',
										flex : 1,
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
										minWidth : 100
									},
									{
										text : "Hotel to Set Time",
										dataIndex : 'actualUnPaidTravelHours',
										flex : 1,
										align : 'right',
										//hidden : true,
										hideable : false,
										editor : {
											xtype : 'customnumberfield',
											selectOnFocus : true,
											maxValue :  99
										},
										minWidth : 125
									},
									{
										text : 'Time In',
										dataIndex : 'timeIn',
										flex : 1,
										align : 'right',
										//hidden : true,
										hideable : false,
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
										minWidth : 80
									},
									{
										xtype : 'checkcolumn',
										text : 'NDB',
										dataIndex : 'isNdb',
										flex : 1,
										align : 'center',
										//hidden : true,
										hideable : false,
										minWidth : 60
									},
									{
										text : 'NDB Out',
										dataIndex : 'ndbTimeOut',
										flex : 1,
										align : 'right',
										reference : 'ndbTimeOutColumn',
										//hidden : true,
										hideable : false,
										editor : {
											xtype : 'customnumberfield',
											selectOnFocus : true,
											maxValue :  36
										},
										minWidth : 80
									},
									{
										text : 'NDB In',
										dataIndex : 'ndbTimeIn',
										flex : 1,
										align : 'right',
										//hidden : true,
										reference : 'ndbTimeInColumn',
										hideable : false,
										editor : {
											xtype : 'customnumberfield',
											selectOnFocus : true,
											maxValue :  36
										},
										minWidth : 80
									},
									{
										xtype : 'checkcolumn',
										text : 'Meal 1 Grace',
										dataIndex : 'meal1Grace',
										flex : 1,
										align : 'center',
										//hidden : true,
										hideable : false,
										/*renderer : function(value, metaData) {
											return "<img src=\"js/ext/resources/images/default/menu/"
													+ (value ? "checked.gif" : "unchecked.gif")
													+ "\" align=\"middle\"/>";
										},*/
										minWidth : 100
									},
									{
										text : 'Meal1 Out',
										dataIndex : 'meal1TimeOut',
										flex : 1,
										align : 'right',
										//hidden : true,
										hideable : false,
										editor : {
											xtype : 'customnumberfield',
											selectOnFocus : true,
											maxValue :  99
										},
										minWidth : 100
									},
									{
										text : 'Meal1 In',
										dataIndex : 'meal1TimeIn',
										flex : 1,
										align : 'right',
										//hidden : true,
										hideable : false,
										editor : {
											xtype : 'customnumberfield',
											selectOnFocus : true,
											maxValue :  99
										},
										minWidth : 100
									},
									{
										xtype : 'checkcolumn',
										text : 'Walking',
										dataIndex : 'isWalkingMeal1',
										flex : 1,
										align : 'center',
										reference : 'walkingMeal1Column',
										//hidden : true,
										hideable : false,
										/*editor : {
											xtype : 'checkcolumn'
										},*/
										minWidth : 100
									},
									{
										xtype : 'checkcolumn',
										text : 'Meal 2 Grace',
										dataIndex : 'meal2Grace',
										flex : 1,
										align : 'center',
										//hidden : true,
										hideable : false,
										/*renderer : function(value, metaData) {
											return "<img src=\"js/ext/resources/images/default/menu/"
													+ (value ? "checked.gif" : "unchecked.gif")
													+ "\" align=\"middle\"/>";
										},*/
										minWidth : 100
									},
									{
										text : "Meal2 Out",
										dataIndex : 'meal2TimeOut',
										flex : 1,
										align : 'right',
										reference : 'meal2TimeOutColumn',
										//hidden : true,
										hideable : false,
										editor : {
											xtype : 'customnumberfield',
											selectOnFocus : true,
											maxValue :  99
										},
										minWidth : 80
									},
									{
										text : "Meal2 In",
										dataIndex : 'meal2TimeIn',
										reference : 'meal2TimeInColumn',
										flex : 1,
										align : 'right',
										//hidden : true,
										hideable : false,
										editor : {
											xtype : 'customnumberfield',
											selectOnFocus : true,
											maxValue :  99
										},
										minWidth : 80
									},
									{
										xtype : 'checkcolumn',
										text : 'Walking',
										dataIndex : 'isWalkingMeal2',
										flex : 1,
										align : 'center',
										//hidden : true,
										hideable : false,
										/*editor : {
											xtype : 'checkcolumn'
										},*/
										minWidth : 80
									},
									{
										xtype : 'checkcolumn',
										text : 'Wrap Grace',
										dataIndex : 'isApplyWrapPeriod',
										flex : 1,
										align : 'center',
										//hidden : true,
										hideable : false,
										/*renderer : function(value, metaData) {
											return "<img src=\"js/ext/resources/images/default/menu/"
													+ (value ? "checked.gif" : "unchecked.gif")
													+ "\" align=\"middle\"/>";
										},*/
										minWidth : 100
									},
									
									{
										text : "Teamster Set Dismissal",
										dataIndex : 'timeSetDismissal',
										flex : 1,
										align : 'right',
										//hidden : true,
										hideable : false,
										editor : {
											xtype : 'customnumberfield',
											selectOnFocus : true,
											maxValue :  99
										},
										minWidth : 150
									},
									
									{
										text : "Out",
										dataIndex : 'timeOut',
										flex : 1,
										align : 'right',
										reference : 'timeOutColumn',
										//hidden : true,
										hideable : false,
										editor : {
											xtype : 'customnumberfield',
											selectOnFocus : true,
											maxValue :  99
										},
										minWidth : 60
									},
									{
										text : "High Hours",
										dataIndex : 'venueHighHours',
										flex : 1,
										align : 'right',
										//hidden : true,
										hideable : false,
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
										flex : 1,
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
										text : "Construction Hours",
										dataIndex : 'venueConstructHours',
										flex : 1,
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
										text : "Construction Maint.",
										dataIndex : 'venueConstructMaintenance',
										reference : 'venueConstructMaintenanceColumn',
										flex : 1,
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
										text : "Rigging Hours",
										dataIndex : 'venueRiggingHours',
										flex : 1,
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
										text : "Rigging Maint.",
										dataIndex : 'venueRiggingMaintenance',
										reference : 'venueRiggingMaintenanceColumn',
										flex : 1,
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
										text : "Base Maint 1X Hours",
										dataIndex : 'venueBaseMaintenance100',
										reference : 'venueBaseMaintenance100Column',
										flex : 1,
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
										text : "Base Maint 1.5X Hours",
										dataIndex : 'venueBaseMaintenance150',
										reference : 'venueBaseMaintenance150Column',
										flex : 1,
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
										flex : 1,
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
										text : "Loading 1X Hours",
										dataIndex : 'venueLoading100',
										flex : 1,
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
										text : "Loading 1.5X Hours",
										dataIndex : 'venueLoading150',
										flex : 1,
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
										text : "Loading 2X Hours",
										dataIndex : 'venueLoading200',
										flex : 1,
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
										xtype : 'checkcolumn',
										text : 'Loading Meal Paid',
										dataIndex : 'isVenueMealPaid',
										flex : 1,
										align : 'center',
										//hidden : true,
										hideable : false,
										/*editor : {
											xtype : 'checkcolumn'
										},*/
										minWidth : 130
									},
									{
										text : "Set to Hotel Time",
										dataIndex : 'unPaidTravelHoursFrom',
										flex : 1,
										align : 'right',
										//hidden : true,
										hideable : false,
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
										flex : 1,
										align : 'right',
										//hidden : true,
										hideable : false,
										editor : {
											xtype : 'customnumberfield',
											selectOnFocus : true,
											maxValue :  99
										},
										minWidth : 80
									},
									{
										text : "Mkup Out",
										dataIndex : 'sagMakeUpWardFromOut',
										flex : 1,
										align : 'right',
										//hidden : true,
										hideable : false,
										editor : {
											xtype : 'customnumberfield',
											selectOnFocus : true,
											maxValue :  99
										},
										minWidth : 80
									},
									
									{
										text : "Trv. St.",
										dataIndex : 'travelFromLeave',
										flex : 1,
										align : 'right',
										//hidden : true,
										hideable : false,
										editor : {
											xtype : 'customnumberfield',
											selectOnFocus : true,
											maxValue :  99
										},
										minWidth : 80
									},
									{
										text : "Trv. End",
										dataIndex : 'travelFromArrive',
										flex : 1,
										align : 'right',
										//hidden : true,
										hideable : false,
										editor : {
											xtype : 'customnumberfield',
											selectOnFocus : true,
											maxValue :  99
										},
										minWidth : 80
									},
									{
										xtype : 'checkcolumn',
										text : 'Wet',
										dataIndex : 'isWet',
										flex : 1,
										align : 'center',
										//hidden : true,
										hideable : false,
										/*editor : {
											xtype : 'checkcolumn'
										},*/
										minWidth : 70
									},
									{
										xtype : 'checkcolumn',
										text : 'Smoke',
										dataIndex : 'isSmoke',
										flex : 1,
										align : 'center',
										//hidden : true,
										hideable : false,
										/*editor : {
											xtype : 'checkcolumn'
										},*/
										minWidth : 90
									},
									{
										xtype : 'checkcolumn',
										text : 'Dust',
										dataIndex : 'isDust',
										flex : 1,
										align : 'center',
										//hidden : true,
										hideable : false,
										/*editor : {
											xtype : 'checkcolumn'
										},*/
										minWidth : 60
									},
									{	xtype : 'checkcolumn',
										text : 'Snow',
										dataIndex : 'isSnow',
										flex : 1,
										align : 'center',
										//hidden : true,
										hideable : false,
										/*editor : {
											xtype : 'checkcolumn'
										},*/
										minWidth : 60
									},
									{
										xtype : 'checkcolumn',
										text : 'Wig',
										dataIndex : 'isWig',
										flex : 1,
										align : 'center',
										//hidden : true,
										hideable : false,
										/*editor : {
											xtype : 'checkcolumn'
										},*/
										minWidth : 60
									},
									{
										xtype : 'checkcolumn',
										text : 'Makeup',
										dataIndex : 'isMakeup',
										flex : 1,
										align : 'center',
										//hidden : true,
										hideable : false,
										/*editor : {
											xtype : 'checkcolumn'
										},*/
										minWidth : 80
									},
									{
										text : "Bump",
										dataIndex : 'isBump',
										flex : 1,
										align : 'right',
										//hidden : true,
										hideable : false,
										editor : {
											xtype : 'customnumberfield',
											selectOnFocus : true,
											maxLength : 10,
											maxValue :  9999999
										},
										minWidth : 80
									},
									{
										text : "Allowance",
										dataIndex : 'isAllowance',
										flex : 1,
										align : 'right',
										//hidden : true,
										hideable : false,
										editor : {
											xtype : 'customnumberfield',
											selectOnFocus : true,
											maxLength : 10,
											maxValue :  9999999
										},
										minWidth : 100
									},
									{
										text : "Stunt Adj.",
										dataIndex : 'sagStuntAdjustment',
										flex : 1,
										align : 'right',
										//hidden : true,
										hideable : false,
										editor : {
											xtype : 'customnumberfield',
											selectOnFocus : true,
											maxLength : 10,
											maxValue :  9999999
										},
										minWidth : 100
									},
									{
										text : "Other Adj.",
										dataIndex : 'OtherAdjustment',
										flex : 1,
										align : 'right',
										//hidden : true,
										hideable : false,
										editor : {
											xtype : 'customnumberfield',
											selectOnFocus : true,
											maxLength : 10,
											maxValue :  9999999
										},
										minWidth : 100
									},
									{
										text : "Drive Time",
										dataIndex : 'driveTime',
										flex : 1,
										align : 'right',
										//hidden : true,
										hideable : false,
										reference : 'driveTimeColumn',
										editor : {
											xtype : 'customnumberfield',
											selectOnFocus : true,
											maxValue :  999
										},
										minWidth : 100
									},
									{   text : 'Work Location',
										dataIndex : 'locationId',
										flex : 1,
										align : 'left',
										hidden : true,
										hideable : false,
										editor : {
											xtype : 'combo',
											selectOnFocus : true,
											valueField : 'locationId',
											displayField : 'locationCode',
											queryMode : 'local',
											margin : '0 0 0 10',
											//labelWidth : 90,
											forceSelection : true,
											allowBlank : false,
											fieldLabel : 'Work Location',
											name : 'locationId',
											bind : {
												store : '{workLocationComboList}'
											}
										},
										minWidth : 125
									},
									{   text : 'State',
										dataIndex : 'workState',
										flex : 1,
										align : 'left',
										hidden : true,
										hideable : false,
										editor : {
											xtype : 'textfield',
											selectOnFocus : true
										},
										minWidth : 90
									},
									{   text : 'Job Title',
										dataIndex : 'contractUnionScheduleOccupationId',
										flex : 1,
										align : 'left',
										//hidden : true,
										hideable : false,
										editor : {
											xtype : 'combo',
											selectOnFocus : true,
											allowBlank : false,
											forceSelection : true,
											bind : {
												store : '{jobTitleComboList}'
											},
											listConfig : {
												minWidth : 300
											},
											valueField : 'contractUnionScheduleOccupationId',
											displayField : 'description',
											tpl: Ext.create('Ext.XTemplate',
									                  '<tpl for=".">',
									                   '<div class="x-boundlist-item">',
									                     '{occupationCode} - {description}',
									                   '</div>',
									                  '</tpl>'
											),
											queryMode : 'local'
										},
										minWidth : 100
									},
									{
										text : "Job 1X Hours",
										dataIndex : 'job100',
										flex : 1,
										align : 'right',
										//hidden : true,
										hideable : false,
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
										flex : 1,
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
										text : "Job 2X Hours",
										dataIndex : 'job200',
										flex : 1,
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
										text : "Scale Rate",
										dataIndex : 'payRate',
										flex : 1,
										align : 'right',
										//hidden : true,
										hideable : false,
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
										flex : 1,
										align : 'right',
										//hidden : true,
										hideable : false,
										editor : {
											xtype : 'customnumberfield',
											selectOnFocus : true,
											decimalPrecision : 4,
											maxValue :  1000000
										},
										minWidth : 100
									},
									{
										text : "Scale OT Rate",
										dataIndex : 'scaleOTRate',
										flex : 1,
										align : 'right',
										hidden : true,
										hideable : false,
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
										flex : 1,
										align : 'right',
										hidden : true,
										hideable : false,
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
										flex : 1,
										align : 'center',
										//hidden : true,
										hideable : false,
										/*editor : {
											xtype : 'checkcolumn'
										},*/
										minWidth : 100
									},
									{	xtype : 'checkcolumn',
										text : 'Waive MP2',
										dataIndex : 'isWaiveMp2',
										flex : 1,
										align : 'center',
										//hidden : true,
										hideable : false,
										/*editor : {
											xtype : 'checkcolumn'
										},*/
										minWidth : 100
									},
									{
										xtype : 'checkcolumn',
										text : 'W. NP',
										dataIndex : 'waiveNP',
										flex : 1,
										align : 'center',
										//hidden : true,
										hideable : false,
										/*editor : {
											xtype : 'checkcolumn'
										},*/
										minWidth : 90
									},
									{
										xtype : 'checkcolumn',
										text : 'W. 150',
										dataIndex : 'waive150',
										flex : 1,
										align : 'center',
										hidden : true,
										hideable : false,
										/*editor : {
											xtype : 'checkcolumn'
										},*/
										minWidth : 90
									},
									{
										text : "Turnaround",
										dataIndex : 'rvHours',
										flex : 1,
										align : 'right',
										//hidden : true,
										hideable : false,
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
										dataIndex : 'rvHoursOverride',
										flex : 1,
										align : 'center',
										//hidden : true,
										hideable : false,
										renderer : function(value, metaData) {
											if ("Y" == value) {
												return "<bold><span style='color:red;'>"
														+ value + "</span></bold>";
											} else {
												return value;
											}
										},
										minWidth : 100
									},
									{
										text : 'Sick/Vacation',
										dataIndex : 'sickOrVacation',
										reference : 'sickOrVacationColumn',
										flex : 1,
										align : 'center',
										hidden : true,
										hideable : false,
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
											tpl: Ext.create('Ext.XTemplate',
									                  '<tpl for=".">',
									                   '<div class="x-boundlist-item">',
									                     '{sickOrVacation} - {description}',
									                   '</div>',
									                  '</tpl>'
											),
											queryMode : 'local',
											name : 'sickOrVacation'
										},
										minWidth : 125
									},
									{
										text : "Hours",
										dataIndex : 'sickOrVacationHours',
										reference : 'sickOrVacationHoursColumn',
										flex : 1,
										align : 'right',
										hidden : true,
										hideable : false,
										editor : {
											xtype : 'numberfield',
											selectOnFocus : true,
											minValue : 0,
											maxValue :  8
										},
										minWidth : 60
									}
									]
							    },
								layout : 'fit',
								margin : '1 2 1 2',
							    dockedItems: [{
							        xtype: 'toolbar',
							        enableOverflow : true,
							        dock: 'top',
							        items: [{
										xtype : 'button',
										text : 'Halfday',
										reference : 'halfdayButton',
										enableToggle : true,
										listeners : {
											click : 'onHalfdayBtnClick'
										}
									},{
										xtype : 'button',
										text : 'Ded 2nd Meal',
										enableToggle : true,
										listeners : {
											click : 'onDed2ndMealBtnClick'
										}
									},{
										xtype : 'button',
										text : 'Drive Time',
										enableToggle : true,
										reference : 'hideDriveTimeButton',
										listeners : {
											click : 'onDriveTimeBtnClick'
										}
									},{
										xtype : 'button',
										text : 'Unpaid Travel',
										enableToggle : true,
										listeners : {
											click : 'onUnpaidTravelBtnClick'
										}
									},{
										xtype : 'button',
										text : "Add'l Job Title",
										reference : 'addJobTitleButton',
										enableToggle : true,
										listeners : {
											click : 'onAdditionalJobTitleBtnClick'
										}
									},{
										xtype : 'button',
										text : "Add'l Work Locs",
										enableToggle : true,
										listeners : {
											click : 'onAdditionalWorkLocationBtnClick'
										}
									},{
										xtype : 'button',
										text : 'Status',
										enableToggle : true,
										listeners : {
											click : 'onStatusBtnClick'
										}
									},{
										xtype : 'button',
										text : 'On Prod',
										enableToggle : true,
										listeners : {
											click : 'onProdBtnClick'
										}
									},{
										xtype : 'button',
										text : 'Work Zone ',
										enableToggle : true,
										listeners : {
											click : 'onWorkZoneBtnClick'
										}
									},{
										xtype : 'button',
										text : 'NDB',
										enableToggle : true,
										listeners : {
											click : 'onNDBBtnClick'
										}
									},{
										xtype : 'button',
										text : 'Grace',
										enableToggle : true,
										listeners : {
											click : 'onGraceBtnClick'
										}
									},{
										xtype : 'button',
										text : 'Walking',
										enableToggle : true,
										listeners : {
											click : 'onWalkingBtnClick'
										}
									},{
										xtype : 'button',
										text : 'MP',
										enableToggle : true,
										listeners : {
											click : 'onMealPenaltyBtnClick'
										}
									},{
										xtype : 'button',
										text : 'Travel Times',
										enableToggle : true,
										listeners : {
											click : 'onTravelTimesBtnClick'
										}
									},{
										xtype : 'button',
										text : 'Keys',
										enableToggle : true,
										listeners : {
											click : 'onKeysBtnClick'
										}
									},{
										xtype : 'button',
										text : 'Days',
										enableToggle : true,
										listeners : {
											click : 'onDaysBtnClick'
										}
									},{
										xtype : 'button',
										text : 'Make Up',
										enableToggle : true,
										listeners : {
											click : 'onMakeUpBtnClick'
										}
									},{
										xtype : 'button',
										text : 'SAG Cbs',
										enableToggle : true,
										listeners : {
											click : 'onSagBtnClick'
										}
									},{
										xtype : 'button',
										text : 'CPJN',
										enableToggle : true,
										listeners : {
											click : 'onCPJNBtnClick'
										}
									},{
										xtype : 'button',
										text : 'Maintenance',
										enableToggle : true,
										listeners : {
											click : 'onMaintenanceBtnClick'
										}
									},{
										xtype : 'button',
										text : 'Truck Loading',
										enableToggle : true,
										listeners : {
											click : 'onTruckLoadingBtnClick'
										}
									},{
										xtype : 'button',
										text : 'Job Title',
										enableToggle : true,
										listeners : {
											click : 'onJobTitleBtnClick'
										}
									},{
										xtype : 'button',
										text : 'Day Split',
										enableToggle : true,
										listeners : {
											click : 'onDaySplitBtnClick'
										}
									},{
										xtype : 'button',
										text : "Add'l Work Location",
										enableToggle : true,
										listeners : {
											click : 'onAdditionalWorkLocationBtnClick'
										}
									}]
							 }, {
							        xtype: 'toolbar',
							        enableOverflow : true,
							        dock: 'bottom',
							        layout : {
							        	type : 'vbox',
							        	align : 'stretch'
							        },
							        items : [{
							        	//navigation buttons
							        	xtype : 'toolbar',
							        	enableOverflow : true,
							        	flex : 1,
							        	items: [ {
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
											reference : 'flaggedCheckBox',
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
										}]
							        },{
							        	// features button
							        	xtype : 'toolbar',
							        	enableOverflow : true,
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
											handler : 'onTotalsBtnClick'
										},{
											xtype : 'button',
											text : 'Details',
											handler : 'onDetailsBtnClick'
										},
										{
											xtype : 'button',
											text : 'Rules',
											handler : 'onRulesBtnClick'
										},
										{
											xtype : 'button',
											text : 'Override',
											reference : 'overrideButton',
											handler : 'onOverrideBtnClick'
										},
										{
											xtype : 'button',
											text : 'Split %',
											handler : 'onSplitPercentBtnClick'
										},
										{
											xtype : 'button',
											text : 'Split Units',
											handler : 'onSplitUnitsBtnClick'
										},
										{
											xtype : 'button',
											text : 'Fringes',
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
											handler : 'onDeductionsBtnClick'
										},{
											xtype : 'button',
											text : 'Allocations',
											handler : 'onAllocationsBtnClick'
										},
										{
											xtype : 'button',
											text : 'Sick/Vacation',
											reference : 'sickVacationButton',
											handler : 'onSickVacationBtnClick'
										},
										{
											xtype : 'button',
											text : 'Help',
											handler : 'onHelpBtnClick'
										}]
							        },{
							        	// Notes
							        	xtype : 'toolbar',
							        	enableOverflow : true,
							        	items: [ {
									        xtype : 'textarea',
									        width : 300,
									        labelAlign : 'top',
									        labelClsExtra : 'timecardCls',
									        reference : 'notesField',
									        fieldLabel : 'Notes'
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
											maxValue : 999999999,
											reference : 'employeeGrossField'
										}]
							        }, {
							        	// Notes
							        	xtype : 'toolbar',
							        	enableOverflow : true,
							        	items: [{
											xtype : 'button',
											text : 'Duplicate Employee to following week',
											handler : 'onDuplicateEmployeeToFollowingWeekBtnClick'
										},{
											xtype : 'button',
											text : 'Input next timecard',
											handler : 'onInputNextTimecardBtnClick'
										},{
											xtype : 'button',
											text : 'Duplicate Employee & Times to following week',
											handler : 'onDuplicateEmployeeAndTimesToFollowingWeekBtnClick'
										},{
											xtype : 'button',
											text : 'Retain times for next timecard',
											handler : 'onRetainTimesForNextTimecardBtnClick'
										},
										{
											//Non venue help button
											xtype : 'button',
											text : 'Help',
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
							    }]
							} ]
				});
