Ext.define('CapsPay.view.eor.Employee',{
	//extend:'Ext.form.Panel',
	extend:'CapsPay.view.common.CustomForm',
	requires:['CapsPay.view.common.CustomForm'],
	xtype:'employeeform',
	isDuplicateBtn:false,
	autoScroll:true,
	bodyPadding:10,
	
     layout:{
    	 type:'column'
     },
     items:[
            {
	    	 columnWidth:0.6,
	    	 xtype:'form',
	    	 border:false,
	    	 fieldDefaults: {
	             msgTarget: 'side',
	             labelWidth: 130,
	             anchor:'100%',
	             labelStyle: 'font-weight:bold'
	         },
	         defaultType:'customtextfield',
	    	 items:[
	    		       {
	    		       xtype:'fieldcontainer',
	    		       layout:{
	    			    	   type:'hbox',
	    			    	   align:'stretch',
	    			    	   pack:'start'
	    		    		   },
	    		       defaultType:'customtextfield',
	    		       items:[{
	    				fieldLabel:'Corp Code',
	    				name:'CorpCode',
	    				flex:1
	    		       },
	    		       {
	    					fieldLabel:'MasterTax Code',
	    					xtype:'customtextfield',
	    					name:'MasterTaxCode',
	    					 margin: '0 0 0 5',
	    					 flex:1
	    			       }]
	    		       },
	    		       {
	    				fieldLabel:'Corp Name',
	    				name:'CorpName'
	    		       },
	    		       {
	    				fieldLabel:'DBA Name',
	    				name:'DBAName'
	    		       },
	    		       {
	    				fieldLabel:'Fed Id',
	    				name:'FedId'
	    		       },
	    		       {
	    				fieldLabel:'Address 1',
	    				name:'Address1'
	    		       },
	    		       {
	    				fieldLabel:'Address 2',
	    				name:'Address2'
	    		       },
	    		       {
	    				fieldLabel:'City',
	    				name:'City'
	    		       },
	    		      /* {
	    				xtype:'combo',
	    				fieldLabel:'State',
	    				name:'State'
	    		       },*/
	    		       {
	    				fieldLabel:'Zip',
	    				name:'Zip'
	    		       },
	    		      /* {
	    				xtype:'combo',
	    				fieldLabel:'Country',
	    				name:'Country'
	    		       },*/
	    		       {
	    				fieldLabel:'Max Pmt Amt',
	    				name:'MaxPmtAmt'
	    		       },
	    		       {
	    				fieldLabel:'Logo Path',
	    				name:'LogoPath'
	    		       },
	    		       {
	    				fieldLabel:'Export Dir',
	    				name:'ExportDir'
	    		       },
	    		       {
	    				fieldLabel:'Accountmate Db',
	    				name:'AccountmateDb'
	    		       },
	    		       {
	    				fieldLabel:'Employer Number',
	    				name:'EmployerNo'
	    		       },
	    		       {
	    				fieldLabel:'Last Invoice No.',
	    				name:'LastInvoiceNum'
	    		       },
	    		       {
	    				xtype:'checkboxfield',
	    				fieldLabel:'Force SUI on Res',
	    				name:'ForceSUIRes'
	    		       },
	    		       {
	    				xtype:'checkboxfield',
	    				fieldLabel:'Is Active',
	    				name:'IsActive'
	    		       },
	    		       {
	    		    	   xtype:'fieldcontainer',
	    		    	   layout:'hbox',
	    		       items:[
	    		       {
	    				xtype:'displayfield',
	    				fieldLabel:'Last updated By',
	    				name:'UpdateUser'
	    		       },
	    		       {
		    				xtype:'tbspacer',
		    				width:'2%'
		    		   },
	    		       {
	    					xtype:'label',
	    					text:' @ '
	    			   },
	    			   {
	    				xtype:'tbspacer',
	    				width:'2%'
	    			   },
	    		       {
	    				xtype:'displayfield',
	    				fieldLabel:'Last Invoice No.',
	    				name:'UpdateDateTime'
	    		       }]}
	    		       ]
	     },
	     {
	    	 columnWidth:0.4,
	    	 layout:'vbox',
	    	 border:false,
	    	 bodyPadding:10,
	    	// margin:'20 0 20 50',
	    	 height:100,
	    	 items:[{
	    		 xtype:'label',
	    		 text:'W2 Period Information'
	    	 },
	    	 {
	    		 xtype:'grid',
		    	 autoScroll:true,
		    	 flex:1,
		    	 border:true,
		    	 columns:[
		    	          {text:'Year',dataIndex:'Year'},
		    	          {text:'Status',dataIndex:'Status'}
		    	 ] 
	    	 }
	    	 ]
	    	 
	     }
            ]
	
});