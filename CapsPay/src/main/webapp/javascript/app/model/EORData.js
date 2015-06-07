Ext.define('CapsPay.model.EORData',{
	extend:'Ext.data.Model',
	fields:[
	        {name:'CorpCode'},
	        {name:'CorpName'},
	        {name:'DBAName'},
	        {name:'FedId'},
	        {name:'Address1'},
	        {name:'Address2'},
	        {name:'City'},
	        {name:'State'},
	        {name:'Zip'},
	        {name:'Country'},
	        {name:'MaxPmtAmt'},
	        {name:'LogoPath'},
	        {name:'ExportDir'},
	        {name:'EmployerNo'},
	        {name:'AccountmateDb'},
	        {name:'LastInvoiceNum'},
	        {name:'IsActive'},
	        {name:'MasterTaxCode'},
	        {name:'ForceSUIRes'},
	        {name:'UpdateUser'},
	        {name:'UpdateDateTime'}
	        ],
	        proxy: {
	            type: 'memory',
	            reader: {
	                type: 'json',
	                rootProperty: 'employees'
	            }
	        }
	
});