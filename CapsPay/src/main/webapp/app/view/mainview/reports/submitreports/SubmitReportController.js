/**
 * Main's reports - Submit reports viewcontroller
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.mainview.reports.submitreports.SubmitReportController', {
					extend : 'Ext.app.ViewController',
					alias : 'controller.main-reports-submitreport-viewctrl',
					requires : [ 'CapsPay.model.reports.ReportParams' ],
					
					onReportComboSelect : function(cmb, record, eOpts) {
						// write code here after report combo select
						this.lookupReference('fieldSetReportParameters').removeAll(true);
						// clearing all reference holder of child items of this
						// container
						this.lookupReference('fieldSetReportParameters').clearReferences();
						// get report params based upon report code
						this.getReportParams(record.get('reportCode'));
					},
					
					getReportParams : function(reportCode) {
						var me = this;
						// get the params list based upon report code
						var rptParamsStore = Helper.getStoreObject('submitReportController/getSubmitReportParams','CapsPay.model.reports.ReportParams', { 'reportCode' : reportCode }, false);
						rptParamsStore.load(function(records, operation, success) {
							if (success) {
								var paramsList = records;
								me.buildReportParamsUI(paramsList);
							}
						});

					},
					
					buildReportParamsUI : function(paramsList) {
						var selectedReport = this.lookupReference('cmbReportList').getSelection();
						var reportParamsFieldSet = this.lookupReference('fieldSetReportParameters');
						for (var i = 0; i < paramsList.length; i++) {
							var parameterType = paramsList[i].get('parameterType');
							var fields = null;
							switch (parameterType) {
							case 'LOOKUPRANGE':
							case 'LOOKUPRANGEV':
								fields = this.createRangeCombo(paramsList[i], i);
								break;
							/*
							 * case 'LOOKUPRANGEV': fields =
							 * this.createRangeCombo(paramsList[i],i); break;
							 */
							case 'LOOKUPCOMBO':
								fields = this.createCombo(paramsList[i], i);
								break;
							case 'DATERANGE':
								fields = this.createDateRange(paramsList[i], i);
								break;
							case 'SEPARATOR':
								fields = {
									xtype : 'box',
									autoEl : {
										tag : 'hr'
									}
								};
								break;
							case 'LOOKUPRADIO':
								fields = this.createRadioGroup(paramsList[i], i);
								break;
							case 'GENERICTEXT':
								fields = this.createGenericTextField(paramsList[i], i);
								break;
							case 'SEARCHRANGE':
								fields = this.createTextFieldRange(paramsList[i], i);
								break;
							default:
								console.log('REPORT PARAMETER NOT FOUND!');
								break;

							}
							if (fields != null)
								reportParamsFieldSet.add(fields);
						}
						// Adding report formats into field set
						var reportFormats = selectedReport.get('reportFormats');
						if (reportFormats != null && reportFormats != undefined
								&& !Ext.isEmpty(reportFormats)) {
							var radioBtns = [];
							Ext.Array.each(reportFormats.split(','), function(
									value, index) {
								radioBtns.push({
									// xtype :'radio',
									name : 'rptFmt',
									margin : '0 0 0 20',
									boxLabel : value,
									inputValue : value
								});
							});
							var fieldSetReportFormats = Ext.create(
									'Ext.form.FieldSet', {
										title : 'Report Format',
										autoHeight : true,
										autoDestroy : true,
										layout : 'hbox',
										items : [ {
											xtype : 'radiogroup',
											reference : 'rdGrpReportFormat',
											items : radioBtns
										} ]
									});

							// adding report formats to field set
							reportParamsFieldSet.add(fieldSetReportFormats);
							// setting default value of report format
							if (this.lookupReference('rdGrpReportFormat')
									&& this.lookupReference('rdGrpReportFormat').items)
								this.lookupReference('rdGrpReportFormat').items.get(0).setValue(true);
						}
						// Adding Submit Button in fieldset
						var submitBtn = Ext.create('Ext.container.Container', {
							style : 'text-align:center',
							items : [ {
								xtype : 'button',
								text : 'Submit Report',
								margin : '10 0 10 0',
								reference : 'btnSubmitReport',
								handler : 'onSubmitBtnClick'
							} ]

						});
						reportParamsFieldSet.add(submitBtn);
						// perform sizing of child items
						this.getView().updateLayout();
						// this.lookupReference('formSubmitReport').doLayout();
						// build dependency
						this.buildDependencies();
					},
					createRangeCombo : function(record, i, defaultValues) {
						var me = this;
						var lookupRangeCmb = Ext.create('Ext.container.Container', {
											layout : {
												type : 'column',
												pack : 'start'
											},
											items : [
													{
														columnWidth : 0.25,
														maxWidth : 150,
														xtype : 'displayfield',
														labelSeparator : '',
														fieldLabel : record.get('parameterPrompt')
													},
													{
														columnWidth : 0.10,
														maxWidth : 15,
														xtype : 'checkbox',
														margin : '0 0 0 20',
														inputValue : 1,
														uncheckedValue : 0,
														//checked : defaultValues == null ? false: true,
														checked : (record.get('defaultValue') == null || record.get('defaultValue') == "") ? false : true,
														reference : 'cbRange'+ i,
														itemId : 'cbRange'+ i,
														listeners : {
															change : 'onLookupRangeComboCheckBoxClick'
														}
													},
													{
														columnWidth : 0.30,
														maxWidth : 300,
														xtype : 'container',
														layout : {
															type : 'vbox',
															align : 'stretch'
														},
														items : [ {
															xtype : 'combo',
															selectOnFocus : true,
															margin : '0 0 0 20',
															valueField : 'sourceReportValue',
															displayField : 'sourceDisplayValue',
															queryMode : 'local',
															multiSelect : true,
															disabled : (record.get('defaultValue') == null || record.get('defaultValue') == "") ? true : false,
															store : me.populateStore(record),
															reference : 'fromRange'+ i
														/*
														 * , store : { fields :
														 * [{name : 'id'},{name :
														 * 'value'}], data : [{
														 * id : '1',value :
														 * 'kamal' }, { id :
														 * '2',value : 'raj' }, {
														 * id : '3',value : 'kk' }] },
														 * listConfig : {
														 * getInnerTpl :
														 * function() { return '<div
														 * class="x-combo-list-item"><img
														 * src="' +
														 * Ext.BLANK_IMAGE_URL + '"
														 * class="chkCombo-default-icon
														 * chkCombo" /> {value}
														 * </div>'; } }
														 */
														} ]
													},
													/*
													 * { columnWidth : 0.30,
													 * maxWidth : 300, xtype :
													 * 'container', layout : {
													 * type : 'vbox' , align :
													 * 'stretch' }, items :[{
													 * xtype:'combo', margin :
													 * '0 0 0 20', valueField
													 * :'id',
													 * displayField:'value',
													 * queryMode:'local', store :
													 * this.populateStore(record),
													 * reference :'fromRange' +i }]
													 *  },
													 */
													{
														columnWidth : 0.30,
														maxWidth : 300,
														xtype : 'container',
														layout : {
															type : 'vbox',
															align : 'stretch'
														},
														items : [ {
															xtype : 'combo',
															selectOnFocus : true,
															margin : '0 0 0 20',
															valueField : 'sourceReportValue',
															displayField : 'sourceDisplayValue',
															queryMode : 'local',
															disabled : (record.get('defaultValue') == null || record.get('defaultValue') == "") ? true : false,
															store : me.populateStore(record),
															reference : 'toRange'+ i
														} ]

													} ]
										});
						if(defaultValues == null){
							Ext.ComponentQuery.query('#cbRange'+i)[0].setValue(false);
						}
						return lookupRangeCmb;
					},
					onLookupRangeComboCheckBoxClick : function(field, newValue, oldValue, eOpts) {
						var currentChkBoxRef = field.getReference();
						if (currentChkBoxRef != undefined && currentChkBoxRef != null) {
							var num = currentChkBoxRef.replace('cbRange', '');
							var fromRange = 'fromRange' + num;
							var toRange = 'toRange' + num;
							if (field.getValue()) {
								this.lookupReference(fromRange).enable();
								this.lookupReference(toRange).enable();
							} else {
								this.lookupReference(fromRange).disable();
								this.lookupReference(toRange).disable();
							}
						}
					},
					createCombo : function(record, i, defaultValues) {
						var me = this;
						var cmb = Ext.create('Ext.container.Container', {
							layout : {
								type : 'column',
								pack : 'start'
							},
							items : [ {
								columnWidth : 0.25,
								maxWidth : 150,
								xtype : 'displayfield',
								labelSeparator : '',
								fieldLabel : record.get('parameterPrompt')
							}, {
								columnWidth : 0.10,
								maxWidth : 15,
								xtype : 'checkbox',
								margin : '0 0 0 20',
								inputValue : 1,
								uncheckedValue : 0,
								checked : (record.get('defaultValue') == null || record.get('defaultValue') == "") ? false : true,
								reference : 'cbLookup' + i,
								listeners : {
									change : 'onLookupComboCheckBoxClick'
								}
							}, {
								columnWidth : 0.30,
								maxWidth : 300,
								xtype : 'container',
								layout : {
									type : 'vbox',
									align : 'stretch'
								},
								items : [ {
									xtype : 'combo',
									selectOnFocus : true,
									margin : '0 0 0 20',
									valueField : 'sourceReportValue',
									displayField : 'sourceDisplayValue',
									queryMode : 'local',
									disabled : (record.get('defaultValue') == null || record.get('defaultValue') == "") ? true : false,
									store : me.populateStore(record),
									reference : 'cmbLookup' + i
								} ]
							} ]
						});

						return cmb;
					},
					onLookupComboCheckBoxClick : function(field, newValue, oldValue, eOpts) {
						var currentChkBoxRef = field.getReference();
						if (currentChkBoxRef != undefined && currentChkBoxRef != null) {
							var num = currentChkBoxRef.replace('cbLookup', '');
							var cmbLookup = 'cmbLookup' + num;
							if (field.getValue()) {
								this.lookupReference(cmbLookup).enable();
							} else {
								this.lookupReference(cmbLookup).disable();
							}
						}
					},
					createDateRange : function(record, i, defaultValues) {
						var me = this;
						defaultValues = {};
						defaultValues.toDate = new Date();
						defaultValues.fromDate = new Date();
						var cbReference = 'cbdateRange' + i;
						var dateRange = // Ext.create('Ext.form.FieldSet',{
						Ext.create('Ext.container.Container', {
											layout : {
												type : 'column',
												pack : 'start'
											},
											items : [
													{
														columnWidth : 0.25,
														maxWidth : 150,
														xtype : 'displayfield',
														labelSeparator : '',
														fieldLabel : record.get('parameterPrompt')
													},
													{
														columnWidth : 0.10,
														maxWidth : 15,
														xtype : 'checkbox',
														margin : '0 0 0 20',
														inputValue : 1,
														uncheckedValue : 0,
														//checked : defaultValues.toDate == null ? false : true,
														checked : (record.get('defaultValue') == null || record.get('defaultValue') == "") ? false : true,
														reference : cbReference,
														listeners : {
															change : 'onDateRangeCheckBoxClick'
														}
													},
													{
														columnWidth : 0.30,
														maxWidth : 300,
														xtype : 'container',
														layout : {
															type : 'vbox',
															align : 'stretch'
														},
														items : [ {
															xtype : 'datefield',
															margin : '0 0 0 20',
															maxWidth : 100,
															format : 'm/d/Y',
															value : defaultValues.fromDate == null ? new Date() : new Date(defaultValues.fromDate),
															disabled : (record.get('defaultValue') == null || record.get('defaultValue') == "") ? true : false,
															reference : 'fromDate'+ i
														} ]
													},
													{
														columnWidth : 0.30,
														maxWidth : 300,
														xtype : 'container',
														layout : {
															type : 'vbox',
															align : 'stretch'
														},
														items : [ {
															xtype : 'datefield',
															margin : '0 0 0 20',
															maxWidth : 100,
															format : 'm/d/Y',
															value : defaultValues.toDate == null ? new Date(): new Date(defaultValues.toDate),
															disabled : (record.get('defaultValue') == null || record.get('defaultValue') == "") ? true : false,
															reference : 'toDate'+ i
														} ]

													} ]
										});

						return dateRange;
					},

					onDateRangeCheckBoxClick : function(field, newValue,
							oldValue, eOpts) {
						var currentChkBoxRef = field.getReference();
						if (currentChkBoxRef != undefined && currentChkBoxRef != null) {
							var num = currentChkBoxRef.replace('cbdateRange','');
							var fromDateRef = 'fromDate' + num;
							var toDateRef = 'toDate' + num;
							if (field.getValue()) {
								this.lookupReference(fromDateRef).enable();
								this.lookupReference(toDateRef).enable();
							} else {
								this.lookupReference(fromDateRef).disable();
								this.lookupReference(toDateRef).disable();
							}
						}
					},
					createRadioGroup : function(record, i, defaultValues) {
						var radioGrp = Ext.create('Ext.form.FieldSet', {
							title : record.get('parameterPrompt'),
							autoHeight : true,
							layout : 'hbox',
							items : [ {
								xtype : 'radiogroup',
								reference : 'rdGrp' + i
							} ]
						});

						this.requestRadioGroupItems(record, 'rdGrp' + i);
						return radioGrp;
					},
					requestRadioGroupItems : function(record, radioGroupReference) {
						var me = this;
						var store = Helper.getStoreObject('submitReportController/populateReportParamCombo','CapsPay.model.reports.ReportParams',
										{
											sourceTable : record.get('sourceTable'),
											sourceDisplayValue : record.get('sourceDisplayValue'),
											sourceReportValue : record.get('sourceReportValue'),
											sourceSql : record.get('sourceSql'),
											filter : record.get('filter'),
											searchValue : ''
										}, false);

						store.load(function(records, operation, success) {
									if (success) {
										var radiogrpItems = [];
										for (var i = 0; i < records.length; i++) {
											radiogrpItems.push({
														// xtype :'radio',
														margin : '0 0 0 20',
														name : record.get('parameterName'),
														boxLabel : records[i].get('sourceDisplayValue'),
														inputValue : records[i].get('sourceReportValue') == 'true' ? 1 : 1,
														uncheckedValue : 0,
														checked : records[i].get('sourceReportValue') == 'true' ? true : false

													});
										}
										if (radiogrpItems.length > 0) {
											// Adding the radio buttons into
											// radio group
											me.lookupReference(radioGroupReference).add(radiogrpItems);
										}
									} else {
										radiogrpItems = [ {
											margin : '0 0 0 20',
											name : 'r',
											boxLabel : 'Yes',
											inputValue : 1,
											uncheckedValue : 0,
											checked : true
										}, {
											margin : '0 0 0 20',
											name : 'r',
											boxLabel : 'No',
											inputValue : 2,
											uncheckedValue : 0,
											checked : false
										} ];
										me.lookupReference(radioGroupReference).add(radiogrpItems);
									}
								});
					},

					createGenericTextField : function(record, i, defaultValues) {
						defaultValues = null;
						// var cbGenericTextFieldRef = 'cbGenericTextField' + i;
						var genericTextField = Ext.create('Ext.container.Container', {
											layout : {
												type : 'column',
												pack : 'start'
											},
											items : [
													{
														columnWidth : 0.25,
														maxWidth : 150,
														xtype : 'displayfield',
														labelSeparator : '',
														fieldLabel : record.get('parameterType')
													},
													{
														columnWidth : 0.10,
														maxWidth : 15,
														xtype : 'checkbox',
														margin : '0 0 0 20',
														inputValue : 1,
														uncheckedValue : 0,
														//checked : defaultValues == null ? false	: true,
														checked : (record.get('defaultValue') == null || record.get('defaultValue') == "") ? false : true,
														reference : 'cbGenericTextField' + i,
														listeners : {
															change : 'onGenericTextCheckBoxClick'
														}
													},
													{
														columnWidth : 0.30,
														maxWidth : 300,
														xtype : 'container',
														layout : {
															type : 'vbox',
															align : 'stretch'
														},
														items : [ {
															xtype : 'textfield',
															margin : '0 0 0 20',
															value : defaultValues == null ? '' : defaultValues,
															disabled : (record.get('defaultValue') == null || record.get('defaultValue') == "") ? true : false,
															reference : 'txtGeneric' + i // ,
														// disabled:
														// '{!(cbGenericTextField'+i+').checked}'
														} ]

													} ]
										});

						return genericTextField;
					},
					onGenericTextCheckBoxClick : function(field, newValue, oldValue, eOpts) {
						var currentChkBoxRef = field.getReference();
						if (currentChkBoxRef != undefined && currentChkBoxRef != null) {
							var num = currentChkBoxRef.replace('cbGenericTextField', '');
							var txtGeneric = 'txtGeneric' + num;
							if (field.getValue()) {
								this.lookupReference(txtGeneric).enable();
							} else {
								this.lookupReference(txtGeneric).disable();
							}
						}
					},

					createTextFieldRange : function(record, i, defaultValues) {
						defaultValues = {};
						defaultValues.to = null;
						defaultValues.from = null;
						var genericTextFieldRange = Ext.create('Ext.container.Container', {
											layout : {
												type : 'column',
												pack : 'start'
											},
											items : [
													{
														columnWidth : 0.25,
														maxWidth : 150,
														xtype : 'displayfield',
														labelSeparator : '',
														fieldLabel : record.get('parameterPrompt')
													},
													{
														columnWidth : 0.10,
														maxWidth : 15,
														xtype : 'checkbox',
														checked : (record.get('defaultValue') == null || record.get('defaultValue') == "") ? false : true,
														margin : '0 0 0 20',
														inputValue : 1,
														uncheckedValue : 0,
														//checked : defaultValues.to == null ? false : true,
														reference : 'cbTextFieldRange' + i,
														listeners : {
															change : 'onGenericTextFieldRangeCheckBoxClick'
														}
													},
													{
														columnWidth : 0.30,
														maxWidth : 300,
														xtype : 'container',
														layout : {
															type : 'vbox',
															align : 'stretch'
														},
														items : [ {
															xtype : 'textfield',
															margin : '0 0 0 20',
															disabled : (record.get('defaultValue') == null || record.get('defaultValue') == "") ? true : false,
															value : defaultValues.from == null ? ''	: defaultValues.from,
															reference : 'searchFrom'+ i
														} ]

													},
													{
														columnWidth : 0.30,
														maxWidth : 300,
														xtype : 'container',
														layout : {
															type : 'vbox',
															align : 'stretch'
														},
														items : [ {
															xtype : 'textfield',
															margin : '0 0 0 20',
															disabled : (record.get('defaultValue') == null || record.get('defaultValue') == "") ? true : false,
															value : defaultValues.to == null ? '' : defaultValues.to,
															reference : 'searchTo' + i
														} ]

													} ]
										});

						return genericTextFieldRange;
					},
					onGenericTextFieldRangeCheckBoxClick : function(field, newValue, oldValue, eOpts) {
						var currentChkBoxRef = field.getReference();
						if (currentChkBoxRef != undefined && currentChkBoxRef != null) {
							var num = currentChkBoxRef.replace('cbTextFieldRange', '');
							var searchFrom = 'searchFrom' + num;
							var searchTo = 'searchTo' + num;
							if (field.getValue()) {
								this.lookupReference(searchFrom).enable();
								this.lookupReference(searchTo).enable();
							} else {
								this.lookupReference(searchFrom).disable();
								this.lookupReference(searchTo).disable();
							}
						}
					},
					populateStore : function(record) {
						var store = Helper.getStoreObject('submitReportController/populateReportParamCombo','CapsPay.model.reports.ReportParams',
										{
											sourceTable : record.get('sourceTable'),
											sourceDisplayValue : record.get('sourceDisplayValue'),
											sourceReportValue : record.get('sourceReportValue'),
											sourceSql : record.get('sourceSql'),
											filter : record.get('filter'),
											searchValue : ''
										}, true);
						return store;
					},
					buildDependencies : function() {

					},
					onSubmitBtnClick : function() {
						// write code after submit button click
						alert('submit report button click');
					}
				});
