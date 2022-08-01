Ext.define('CapsPay.view.common.uploadsearch.UploadImportStore', {
    extend: 'Ext.data.Store',

    fields : [
	{name : 'fileName', type : 'string'},
	{name : 'file', type : 'auto'}
	]
});
