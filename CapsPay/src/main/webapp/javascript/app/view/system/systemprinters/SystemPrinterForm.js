/**
 * This is SystemPrinter form
 * @author svangara
 */

Ext.define('CapsPay.view.system.systemprinters.SystemPrinterForm',{
	extend:'CapsPay.view.common.CustomForm',
	requires:['CapsPay.view.common.CustomForm'],
	xtype:'systemprinterform',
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
				xtype : 'fieldcontainer',
				layout : 'hbox',
				anchor : '80%',
				items : [ {
					xtype : 'displayfield',
					fieldLabel : 'Update Userid',
					name : 'updateUserid'
				}, {
					xtype : 'tbspacer',
					width : '2%'
				},
		
				{
					xtype : 'tbspacer',
					width : '10%'
				}, {
					xtype : 'displayfield',
					fieldLabel : 'Update Date',
					name : 'updateDatetime'
				} ]
 	       }
	       ]
});