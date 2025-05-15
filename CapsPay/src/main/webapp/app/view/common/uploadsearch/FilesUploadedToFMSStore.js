Ext.define('CapsPay.view.common.uploadsearch.FilesUploadedToFMSStore', {
    extend: 'Ext.data.Store',
    fields : [
        {name : 'fileName', type : 'string'},
        {name: 'fileReferenceId', type: 'string'}
    ]
});