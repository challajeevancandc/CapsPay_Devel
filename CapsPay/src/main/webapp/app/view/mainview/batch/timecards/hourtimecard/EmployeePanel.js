/**
 * Hour timecard view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.mainview.batch.timecards.hourtimecard.EmployeePanel', {
					extend : 'Ext.form.Panel',
					xtype : 'batch-hourtimecard-employeepanel',
					height : 100,
					requires : [
							'Ext.container.Container',
							'Ext.form.Panel' ],
					/*layout : {
						type : 'absolute'//,
						//align : 'stretch',
						//pack : 'start'
					},
					defaultType: 'displayfield',*/
					items : [
					   {
						   xtype : 'fieldcontainer',
						   layout : {
							   type : 'hbox',
						   },
						   items : [{
						 xtype : 'label',
						/* x : 10,
					     y : 10,*/
					     text : 'projectInfoLbl',
					     reference : 'projectInfoLbl'
					}, {
						 xtype : 'label',
						 margin : '10 0 0 100',
						/* x : 400,
					     y : 10,*/
					     text : 'computedByInfoLbl',
					     reference : 'computedByInfoLbl'
						   }]
					   }  ,    
					     /*    
					         {
						 xtype : 'label',
						 x : 10,
					     y : 10,
					     text : 'projectInfoLbl',
					     reference : 'projectInfoLbl'
					}, {
						 xtype : 'label',
						 x : 400,
					     y : 10,
					     text : 'computedByInfoLbl',
					     reference : 'computedByInfoLbl'
					} ,*/
					{
						 xtype : 'label',
						/* x : 10,
					     y : 40,*/
					     text : 'EID',
					     reference : 'computedByInfoLbl'
					}
/*					,
					{
						 xtype : 'displayfield',
						 x : 25,
					     y : 80,
					     fieldLabel : 'EID',
					     labelAlign : 'top',
					     value : "EID234444",
					     reference : 'ssnField'
					},
					{
						 xtype : 'displayfield',
						 x : 200,
					     y : 40,
					     fieldLabel : 'Last Name',
					     labelAlign : 'top',
					     value : "hgjghjghj",
					     reference : 'lastNameField'
					},
					{
						 xtype : 'displayfield',
						 x : 300,
					     y : 40,
					     fieldLabel : 'First Name',
					     labelAlign : 'top',
					     value : "hgjghjghjhj",
					     reference : 'firstNameField'
					},
					{
						 xtype : 'displayfield',
						 x : 400,
					     y : 40,
					     fieldLabel : 'Employee Type',
					     labelAlign : 'top',
					     value : "ghjhgjghjhgj",
					     reference : 'employeeTypeField'
					},
					{
						 xtype : 'displayfield',
						 x : 500,
					     y : 40,
					     fieldLabel : 'Address',
					     labelAlign : 'top',
					     value : "hgjghjhjhgj",
					     hidden : true,
					     reference : 'addressField'
					},
					{
						 xtype : 'displayfield',
						 x : 600,
					     y : 40,
					     fieldLabel : 'Corporation Name',
					     labelAlign : 'top',
					     value : "hgjhgjghj",
					     hidden : true,
					     reference : 'corporationNameField'
					}*/
					]
				});
