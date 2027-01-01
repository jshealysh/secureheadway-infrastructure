"""Read-only, mocked Kubernetes/CRI regression tests. No infrastructure access."""
import importlib.util
import pathlib, copy, json, re
p = pathlib.Path(__file__).resolve().parents[2]/'installation/installation-runbook-scripts/AWX-011-Guest-R04.py'
spec = importlib.util.spec_from_file_location('candidate_probe', p)
m = importlib.util.module_from_spec(spec); spec.loader.exec_module(m)
manifest = 'sha256:d6fca88c8c26e143b1fc71cc60db3b0ee06c43cc46fd395e902dcec3dbc5af9b'
config = 'sha256:f5df180d3d5934ae22cd08020624e2445ac5c9f71e22ccbab9f61582072a5217'
repo = 'quay.io/ansible/awx-ee'; image = repo+':24.6.1@'+manifest
pod = {'metadata':{'name':'automation-job-42-k5p7w','generateName':'automation-job-42-','uid':'11111111-2222-3333-4444-555555555555','labels':{'ansible-awx-job-id':'42'}},'spec':{'containers':[{'name':'worker','image':image,'args':['ansible-runner','worker','--private-data-dir=/runner']}]},'status':{'containerStatuses':[{'name':'worker','containerID':'containerd://'+'a'*64,'imageID':config}],'phase':'Running'}}
cri = {'status':{'id':config,'repoDigests':[repo+'@'+manifest]}}
def run(samples, cri_result=cri):
    seq=iter(samples)
    def kube(*args):
        assert args==('get','pods','-n','awx','-l','ansible-awx-job-id')
        return {'items':next(seq)}
    def crictl(*args):
        assert args==('/usr/local/bin/k3s','crictl','inspecti',config)
        return json.dumps(cri_result)
    m.time.sleep=lambda _:None
    return m.capture_job({'NS':'awx','kubejson':kube,'APP_IMAGES':{'ee':{'repository':repo,'amd64':manifest,'config':config,'index':'sha256:'+'f'*64}},'pinned':lambda _:image,'run':crictl,'BIN':'/usr/local/bin/k3s'})
def reject(label,fn,reason):
    try:fn()
    except RuntimeError as e:assert reason in str(e),(label,str(e)); print('PASS reject '+label)
    else:raise AssertionError(label)
def with_meta(**kw):
    x=copy.deepcopy(pod);x['metadata'].update(kw);return x
for x in (pod,with_meta(name='automation-job-42',generateName='')):
    proof=run([[],[x],[]])['proof']
    assert proof['job_id']==42 and proof['manifest']==manifest and proof['pod']==x['metadata']['name'] and proof['pod_generate_name']==x['metadata']['generateName']
    print('PASS capture '+proof['pod'])
legacy=with_meta(name='automation-job-42');del legacy['metadata']['generateName']
assert run([[],[legacy],[]])['proof']['pod_generate_name']==''
print('PASS capture explicit name with absent generateName')
cases=[
 ('wrong ID prefix',with_meta(name='automation-job-420-k5p7w',generateName='automation-job-420-')),
 ('mismatching generateName',with_meta(generateName='automation-job-43-')),
 ('missing generateName',with_meta(generateName='')),
 ('malformed generateName',with_meta(generateName=None)),
 ('short suffix',with_meta(name='automation-job-42-k5p7')),
 ('long suffix',with_meta(name='automation-job-42-k5p7wx')),
 ('uppercase suffix',with_meta(name='automation-job-42-K5p7w')),
 ('extra delimiter',with_meta(name='automation-job-42-k5-p7w')),
 ('trailing newline',with_meta(name='automation-job-42-k5p7w\n')),
 ('explicit name with conflicting generateName',with_meta(name='automation-job-42')),
]
for label,x in cases:reject(label,lambda:run([[],[x]]),'name/generateName')
reject('invalid label',lambda:run([[],[with_meta(labels={'ansible-awx-job-id':'042'})]]),'ID label')
reject('invalid UID',lambda:run([[],[with_meta(uid='bad')]]),'pod UID')
reject('existing job',lambda:run([[pod]]),'Existing AWX job')
reject('multiple jobs',lambda:run([[],[pod,pod]]),'Multiple AWX job')
reject('changed UID',lambda:run([[],[pod],[with_meta(uid='22222222-2222-3333-4444-555555555555')]]),'Job pod changed')
reject('changed name under same UID',lambda:run([[],[pod],[with_meta(name='automation-job-42-m8n2x')]]),'Job pod changed')
wrong=copy.deepcopy(pod);wrong['spec']['containers'][0]['image']=repo+':24.6.1'
reject('mutable tag',lambda:run([[],[wrong]]),'approved isolated runner')
wrong=copy.deepcopy(pod);wrong['status']['containerStatuses'][0]['imageID']='sha256:'+'b'*64
reject('wrong runtime image',lambda:run([[],[wrong]]),'runtime image digest')
wrong=copy.deepcopy(cri);wrong['status']['repoDigests']=[]
reject('unresolved CRI manifest',lambda:run([[],[pod]],wrong),'CRI manifest/config')
wrong=copy.deepcopy(pod);wrong['spec']['hostPID']=True
reject('unexpected host access',lambda:run([[],[wrong]]),'Unexpected job pod access')
wrong=copy.deepcopy(pod);wrong['status']['containerStatuses'][0]['containerID']='containerd://'+'b'*64
reject('replaced runtime container',lambda:run([[],[pod],[wrong]]),'container replaced')
print('PASS 3 positive and 21 negative runtime fixtures')
