/**
 * This is SystemPrinter form
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.system.systemprinters.SystemPrinterForm',{
	extend:'CapsPay.view.common.CustomForm',
	requires:['CapsPay.view.common.CustomForm'],
	xtype:'system-systemprinterform',
	isDuplicateBtn:true,
	autoScroll:true,
	bodyPadding:10,
	defaults:{
		xtype:'customtextfield',
		layout:'anchor',
		labelWidth:130
	},
	fieldDefaults: {
        msgTarget: 'side',
        anchor:'100%',
//        labelStyle: 'font-weight:bold'
    },
	items:[
	       {
			fieldLabel:'idPrinter',
			anchor:'40%',
			maxLength:15,
			hidden:true,
			name:'idPrinter'
		   },
	       {
			fieldLabel:'Printer Name',
			anchor:'35%',
			maxLength:15,
			name:'printerName'
	       },
	       {
	    	   	xtype : 'combo',
		   		fieldLabel : 'Office',
		   		bind : {
		   			store : '{officeList}'
		   		},
		   		valueField : 'id',
		   		displayField : 'processCenterName',
		   		queryMode : 'local',
		   		reference : 'officeListComb',
		   		anchor : '35%',
		   		forceSelection : true,
		   		name : 'idOffice'
	       },
	       {
	    	   xtype:'fieldcontainer',
	    	   anchor:'80%',
	    	   layout:'hbox',
	    	   items:[
						{
							   xtype:'checkbox',
							   fieldLabel:'Report Printer',
						//	   anchor:'60%',
							   name:'reportPrinter',
							   inputValue : 1,
							   unCheckedValue : 0,
							   checked : true
						},
						{
							   xtype:'checkbox',
							   fieldLabel:'Check Printer',
						//	   anchor:'25%',
						//	   maxLength:40,
							   name:'checkPrinter'
						},
	    	          ]
	       },
	       {
   			xtype : 'container',
   			layout : 'hbox',
   			padding : '5 5 0 0',
//   			anchor : '80%',
   			items : [ {
   				xtype : 'displayfield',
   				fieldLabel : 'Last updated By'
   			},
   			{
   				xtype : 'tbspacer',
   				width : 5
   			}, 
   			{
   				xtype : 'displayfield',
   				name : 'updateUser'
   			},
   			{
   				xtype : 'tbspacer',
   				width : 50
   			}, 
   			{
   				xtype : 'label',
   				text : ' @ '
   			}, {
   				xtype : 'tbspacer',
   				width : 5
   			}, {
   				xtype : 'displayfield',
   				fieldLabel : '',
   				name : 'updateDatetime'
   			} ]
   		}
	       ]
});