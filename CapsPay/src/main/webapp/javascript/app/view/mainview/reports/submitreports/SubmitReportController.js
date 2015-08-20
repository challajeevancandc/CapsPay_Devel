/**
 * Main's reports - Submit reports viewcontroller
 * 
 * @author kshahu
 */

Ext.define(
		'CapsPay.view.mainview.reports.submitreports.SubmitReportController', {
			extend : 'Ext.app.ViewController',
			alias : 'controller.main-reports-submitreport-viewctrl',
			requires :['CapsPay.model.reports.ReportParams'],
			onReportComboSelect : function(cmb,record,eOpts){
				// write code here after report combo select
				this.lookupReference('fieldSetReportParameters').removeAll(true);
				// get report params based upon report code
				this.getReportParams(record.get('reportCode'));
			},
			getReportParams : function (reportCode){
				var me = this;
				// get the params list based upon report code
				var rptParamsStore = Helper.getStoreObject('submitReportController/getSubmitReportParams1',
				'CapsPay.model.reports.ReportParams',{reportCode : reportCode},
				false
				);
				rptParamsStore.load(function(records,operation,success){
					if(success){
						var paramsList = records;
						me.buildReportParamsUI(paramsList);
					}
				});
				
			},
			buildReportParamsUI : function(paramsList){
				debugger;
				var selectedReport = this.lookupReference('cmbReportList').getSelection();
				var reportParamsFieldSet = this.lookupReference('fieldSetReportParameters');
				
				for(var i=0;i<paramsList.length;i++){
					var paramType = paramsList[i].get('paramType');
					var fields = null;
					switch(paramType){
					case 'LOOKUPRANGE','LOOKUPRANGEV':
						fields = this.createRangeCombo(paramsList[i],i);
						break;
					/*case 'LOOKUPRANGEV':
						fields = this.createRangeCombo(paramsList[i],i);			
						break;*/
					case 'LOOKUPCOMBO':
						fields=this.createCombo(paramsList[i],i);
						break;
					case 'DATERANGE':
						fields=this.createDateRange(paramsList[i],i);
						break;
					case 'SEPARATOR':
						fields={
								xtype : 'box',
								autoEl : {
									tag : 'hr'
								}
							};
						break;
					case 'LOOKUPRADIO':
						fields=this.createRadioGroup(paramsList[i],i);
						break;
					case 'GENERICTEXT':
						fields=this.createGenericTextField(paramsList[i],i);
						break;
					case 'SEARCHRANGE':
						fields=this.createTextFieldRange(paramsList[i],i);
						break;
					default :
						console.log('REPORT PARAMETER NOT FOUND!');
						break;
						
					}
					if(fields != null)
					reportParamsFieldSet.add(fields);
				}
				// Adding report formats into field set
				var reportFormats = selectedReport.get('reportFormats');
				if(reportFormats !=null && reportFormats !=undefined && !Ext.isEmpty(reportFormats)){
					var radioBtns = [];
					Ext.Array.each(reportFormats.split(','),function(value,index){
						radioBtns.push({
							xtype :'radiobutton',
							name :'rptFmt',
							boxLabel : value,
							inputValue :value
						});
					});
					var fieldSetReportFormats = Ext.create('Ext.form.FieldSet',{
						title :'Report Format',
						autoHeight:true,
						items:[{
							xtype : 'radiogroup',
							reference : 'rdGrpReportFormat',
							items:radioBtns
						}]
					});
					this.lookupReference('rdGrpReportFormat').get(0).setValue(true);
					
					reportParamsFieldSet.add(fieldSetReportFormats);
				}
				// Adding Submit Button in fieldset
				var submitBtn = Ext.create('Ext.container.Container',{
					style:'text-align:center',
					items:[{
						xtype : 'button',
						text:'Submit Report',
						reference : 'btnSubmitReport',
						handler:'onSubmitBtnClick'
					}]
					
				});
				reportParamsFieldSet.add(submitBtn);
				
				// build dependency
				this.buildDependencies();
			},
			createRangeCombo:function(record,i,defaultValues){
				var lookupRangeCmb=Ext.create('Ext.container.Container',{
					layout:{
						type:'hbox',
						pack:'start'
					},
					items:[
					       {
					    	   xtype :'label',
					    	   text : record.get('paramPrompt')
					       },
					       {
					    	   xtype :'checkbox',
					    	   inputValue : 1,
					    	   uncheckedValue:0,
					    	   checked : defaultValues == null ? false : true,
					    	   reference :'cmbRange' +i
					       },
					       {
					    	   xtype:'combo',
					    	   valueField :'id',
					    	   displayField:'value',
					    	   queryMode:'local',
					    	   store : this.populateStore(record),
					    	   disabled: '{!(cmbRange'+i+').checked}'
					       },
					       {
					    	   xtype:'combo',
					    	   valueField :'id',
					    	   displayField:'value',
					    	   queryMode:'local',
					    	   store : this.populateStore(record),
					    	   disabled: '{!(cmbRange'+i+').checked}'
					       }]
				});
				
				return lookupRangeCmb;
			},
			createCombo:function(record,i,defaultValues){
				var cmb=Ext.create('Ext.container.Container',{
					layout:{
						type:'hbox',
						pack:'start'
					},
					items:[
					       {
					    	   xtype :'label',
					    	   text : record.get('paramPrompt')
					       },
					       {
					    	   xtype :'checkbox',
					    	   inputValue : 1,
					    	   uncheckedValue:0,
					    	   checked : defaultValues == null ? false : true,
					    	   reference :'chk' +i
					       },
					       {
					    	   xtype:'combo',
					    	   valueField :'reportValue',
					    	   displayField:'displayValue',
					    	   queryMode:'local',
					    	   store : this.populateStore(record),
					    	   disabled: '{!(chk'+i+').checked}'
					       }]
				});
				
				return cmb;
			},
			createDateRange:function(record,i,defaultValues){
				var dateRange=Ext.create('Ext.container.Container',{
					layout:{
						type:'hbox',
						pack:'start'
					},
					items:[
					       {
					    	   xtype :'label',
					    	   text : record.get('paramPrompt')
					       },
					       {
					    	   xtype :'checkbox',
					    	   inputValue : 1,
					    	   uncheckedValue:0,
					    	   checked : defaultValues.toDate == null ? false : true,
					    	   reference :'cbdateRange' +i
					       },
					       {
					    	   xtype:'datefield',
					    	   format : 'm/d/Y', 
					    	   value : defaultValues.fromDate == null ? new Date() : new Date(defaultValues.fromDate),
					    	   disabled: '{!(cbdateRange'+i+').checked}'
					       },
					       {
					    	   xtype:'datefield',
					    	   format : 'm/d/Y', 
					    	   value : defaultValues.toDate == null ? new Date() : new Date(defaultValues.toDate),
					    	   disabled: '{!(cbdateRange'+i+').checked}'
					       }
					       ]
				});
				
				return dateRange;
			},
			createRadioGroup:function(record,i,defaultValues){
				var radioGrp=Ext.create('Ext.form.FieldSet',{
					title :record.get('paramPrompt'),
					autoHeight:true,
					items:[{
						xtype : 'radiogroup',
						reference : 'rdGrp'+i
					}]
				});
				
				this.requestRadioGroupItems(record,'rdGrp'+i);
				return radioGrp;
			},
			requestRadioGroupItems: function (record,radioGroupReference){
				var store = Helper.getStoreObject('submitReportController/populateReportParamCombo',
						'CapsPay.model.reports.ReportParams',
				{
					sourceTable : record.get('sourceTable'),
					sourceDisplayValue :record.get('sourceDisplayValue'),
					sourceReportValue : reocrd.get('sourceReportValue'),
					sourceSql : reocrd.get('sourceSql'),
					filter : record.get('filter'),
					searchValue : searchValue
				},
				false
				);
				
				store.load(function(records,operation,success){
					if(success){
						var radiogrpItems=[];
						for(var i = 0 ; i< records.length; i++){
							 radiogrpItems.push({
									xtype :'radiobutton',
									name :record.get('paramName'),
									boxLabel : records[i].get('sourceDisplayValue'),
									inputValue :records[i].get('sourceReportValue') == 'true' ? 1 : 1,
									uncheckedValue : 0,
									checked : records[i].get('sourceReportValue') == 'true' ? true : false,
									
								});
						}
						if(radiogrpItems.length>0){
							//Adding the radio buttons into radio group
							this.lookupReference(radioGroupReference).add(radiogrpItems);
						}
					}
				});
			},
			
			createGenericTextField : function(record,i,defaultValues){
				var genericTextField=Ext.create('Ext.container.Container',{
					layout:{
						type:'hbox',
						pack:'start'
					},
					items:[
					       {
					    	   xtype :'label',
					    	   text : record.get('paramPrompt')
					       },
					       {
					    	   xtype :'checkbox',
					    	   inputValue : 1,
					    	   uncheckedValue:0,
					    	   checked : defaultValues == null ? false : true,
					    	   reference :'cbGenericTextField' +i
					       },
					       {
					    	   xtype:'textfield',
					    	   value : defaultValues == null ? '' : defaultValues,
					    	   disabled: '{!(cbGenericTextField'+i+').checked}'
					       }
					       ]
				});
				
				return genericTextField;
			},
			
			createTextFieldRange : function(record,i,defaultValues){
				var genericTextFieldRange=Ext.create('Ext.container.Container',{
					layout:{
						type:'hbox',
						pack:'start'
					},
					items:[
					       {
					    	   xtype :'label',
					    	   text : record.get('paramPrompt')
					       },
					       {
					    	   xtype :'checkbox',
					    	   inputValue : 1,
					    	   uncheckedValue:0,
					    	   checked : defaultValues.to == null ? false : true,
					    	   reference :'cbTextFieldRange' +i
					       },
					       {
					    	   xtype:'textfield',
					    	   value : defaultValues.from == null ? '' : defaultValues.from,
					    	   disabled: '{!(cbTextFieldRange'+i+').checked}'
					       },
					       {
					    	   xtype:'textfield',
					    	   value : defaultValues.to == null ? '' : defaultValues.to,
					    	   disabled: '{!(cbTextFieldRange'+i+').checked}'
					       }
					       ]
				});
				
				return genericTextFieldRange;
			},
			
			populateStore : function(record){
				var store = Helper.getStoreObject('submitReportController/populateReportParamCombo',
						'CapsPay.model.reports.ReportParams',
				{
					sourceTable : record.get('sourceTable'),
					sourceDisplayValue :record.get('sourceDisplayValue'),
					sourceReportValue : reocrd.get('sourceReportValue'),
					sourceSql : reocrd.get('sourceSql'),
					filter : record.get('filter'),
					searchValue : searchValue
				},
				true
				);
				return store ;
			},
			buildDependencies : function(){
				
			},
			onSubmitBtnClick : function(){
				// write code after submit button click
			}
		});
