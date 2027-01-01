"""Native-command-shaped offline fixtures; no Kubernetes/CRI or infrastructure access."""
import copy
import importlib.util
import json
import pathlib
import stat
import subprocess
from types import SimpleNamespace
from unittest.mock import patch

p=pathlib.Path(__file__).resolve().parents[3]/'installation/installation-runbook-scripts/AWX-011-Guest-R05.py'
spec=importlib.util.spec_from_file_location('probe',p)
m=importlib.util.module_from_spec(spec);spec.loader.exec_module(m)
repo='quay.io/ansible/awx-ee'
manifest='sha256:d6fca88c8c26e143b1fc71cc60db3b0ee06c43cc46fd395e902dcec3dbc5af9b'
config='sha256:f5df180d3d5934ae22cd08020624e2445ac5c9f71e22ccbab9f61582072a5217'
index='sha256:89593d2a0268acacdbd1c075d8810ab50d961cf7769e36de19219bb6cb4efcc1'
image=repo+':24.6.1@'+manifest
endpoint='unix:///run/k3s/containerd/containerd.sock'
base_argv=['/usr/local/bin/k3s','crictl','--runtime-endpoint',endpoint,'--image-endpoint',endpoint,'--timeout','5s']
version='Version:  0.1.0\nRuntimeName:  containerd\nRuntimeVersion:  v2.3.8-k3s1\nRuntimeApiVersion:  v1\n'
good={'status':{'id':config,'repoDigests':[repo+'@'+manifest]}}
v={'NS':'awx','APP_IMAGES':{'ee':{'repository':repo,'amd64':manifest,'config':config,'index':index}},
   'pinned':lambda _:image,'BIN':'/usr/local/bin/k3s','safe_dir':lambda _:None}
pod={'metadata':{'name':'automation-job-42-k5p7w','generateName':'automation-job-42-','uid':'11111111-2222-3333-4444-555555555555','labels':{'ansible-awx-job-id':'42'}},
     'spec':{'containers':[{'name':'worker','image':image,'args':['ansible-runner','worker','--private-data-dir=/runner']}]},
     'status':{'containerStatuses':[{'name':'worker','containerID':'containerd://'+'a'*64,'imageID':repo+'@'+manifest,
                                     'restartCount':0,'state':{'running':{'startedAt':'2026-12-31T14:00:05Z'}}}],'phase':'Running'}}
def response(out='',err='',code=0):
    return SimpleNamespace(stdout=out,stderr=err,returncode=code)
def not_found(ref):
    return response(err='time="2026" level=fatal msg="no such image \\"'+ref+'\\" present"',code=1)
def mock_run(replies, calls):
    replies=iter(replies)
    def run(argv,**kwargs):
        assert argv[:len(base_argv)]==base_argv,argv
        assert kwargs=={'capture_output':True,'text':True,'check':False,'timeout':8}
        suffix=argv[len(base_argv):]
        assert suffix==['version'] or (suffix[:4]==['inspecti','--output','json','--quiet'] and len(suffix)==5),suffix
        calls.append(suffix)
        expected,reply=next(replies)
        assert expected==suffix,(expected,suffix)
        if isinstance(reply,Exception):raise reply
        return reply
    return run
def ask(ref, reply=None):
    return (['inspecti','--output','json','--quiet',ref], response(json.dumps(good)) if reply is None else reply)
def verify_lookup(actual,replies):
    calls=[]
    with patch.object(m,'verify_cri_socket'),patch.object(m.subprocess,'run',side_effect=mock_run(replies,calls)):
        return m.resolve_job_image(v,actual),calls
positives=negatives=0
def yes(label,fn):
    global positives
    fn();positives+=1;print('PASS '+label)
def no(label,fn,reason):
    global negatives
    try:fn()
    except RuntimeError as e:assert reason in str(e),(label,str(e))
    else:raise AssertionError(label)
    negatives+=1;print('PASS reject '+label)
def assert_resolution(actual,ref,mode,replies):
    proof,calls=verify_lookup(actual,replies)
    assert proof==dict(manifest=manifest,config=config,repo_digest=repo+'@'+manifest,
                       cri_endpoint=endpoint,cri_lookup=ref,cri_lookup_mode=mode)
    assert len(calls)==len(replies)
for d in (manifest,index):
    yes('qualified '+d[:15],lambda d=d:assert_resolution(d,repo+'@'+d,'observed-repo-digest',[ask(repo+'@'+d)]))
yes('direct config ID',lambda:assert_resolution(config,config,'observed-config',[ask(config)]))
yes('only explicit missing alias permits exact config fallback',lambda:assert_resolution(manifest,config,'verified-config-fallback',[ask(repo+'@'+manifest,not_found(repo+'@'+manifest)),ask(config)]))
no('missing config ID',lambda:verify_lookup(config,[ask(config,not_found(config))]),'observed config ID absent')
no('unapproved observed digest',lambda:verify_lookup('sha256:'+'b'*64,[]),'runtime image digest differs')
no('no fallback on connection failure',lambda:verify_lookup(manifest,[ask(repo+'@'+manifest,response(err='rpc error: code = Unavailable; TOKEN_DO_NOT_PRINT',code=1))]),'endpoint unavailable')
no('no fallback on permission failure',lambda:verify_lookup(manifest,[ask(repo+'@'+manifest,response(err='permission denied',code=1))]),'permission denied')
no('no fallback on other image string not found',lambda:verify_lookup(manifest,[ask(repo+'@'+manifest,not_found('other'))]),'command failed')
no('timeout',lambda:verify_lookup(manifest,[ask(repo+'@'+manifest,subprocess.TimeoutExpired('test',8))]),'timed out')
no('malformed JSON',lambda:verify_lookup(config,[ask(config,response('{'))]),'Malformed CRI')
no('missing repoDigests',lambda:verify_lookup(config,[ask(config,response(json.dumps({'status':{'id':config}})))]),'Malformed CRI')
no('wrong immutable manifest',lambda:verify_lookup(manifest,[ask(repo+'@'+manifest,response(json.dumps({'status':{'id':config,'repoDigests':[repo+'@'+index]}})))]),'manifest/config mapping differs')
no('wrong config no fallback',lambda:verify_lookup(manifest,[ask(repo+'@'+manifest,response(json.dumps({'status':{'id':'sha256:'+'a'*64,'repoDigests':[repo+'@'+manifest]}})))]),'manifest/config mapping differs')
no('fallback without child manifest',lambda:verify_lookup(index,[ask(repo+'@'+index,not_found(repo+'@'+index)),ask(config,response(json.dumps({'status':{'id':config,'repoDigests':[repo+'@'+index]}})))]),'manifest/config mapping differs')
no('empty status',lambda:verify_lookup(config,[ask(config,response())]),'empty or excessive')
# verify exact socket ownership/type without a real socket
with patch.object(pathlib.Path,'lstat',return_value=SimpleNamespace(st_mode=stat.S_IFSOCK|0o660,st_uid=0,st_gid=0)):
    yes('trusted socket',lambda:m.verify_cri_socket(v))
for label,st in [('symlink',SimpleNamespace(st_mode=stat.S_IFLNK|0o777,st_uid=0,st_gid=0)),
                 ('not root',SimpleNamespace(st_mode=stat.S_IFSOCK|0o660,st_uid=1000,st_gid=0)),
                 ('world write',SimpleNamespace(st_mode=stat.S_IFSOCK|0o666,st_uid=0,st_gid=0)),
                 ('untrusted group write',SimpleNamespace(st_mode=stat.S_IFSOCK|0o660,st_uid=0,st_gid=1000))]:
    with patch.object(pathlib.Path,'lstat',return_value=st):
        no(label,lambda:m.verify_cri_socket(v),'ownership or type differs')
def capture(samples,replies,ver=version):
    calls=[];it=iter(samples)
    def kube(*args):
        assert args==('get','pods','-n','awx','-l','ansible-awx-job-id')
        item=next(it)
        if isinstance(item,Exception):raise item
        return {'items':item}
    with patch.object(m,'verify_cri_socket'),patch.object(m.subprocess,'run',side_effect=mock_run([(['version'],response(ver))]+replies,calls)),patch.object(m.time,'sleep'),patch.object(m,'utc',return_value='2026-12-31T14:00:08+00:00'):
        result=m.capture_job(dict(v,kubejson=kube))
    return result['proof'],calls
def successful_capture(samples,expected_state):
    proof,calls=capture(samples,[ask(repo+'@'+manifest)])
    assert proof['capture_state']==expected_state and proof['manifest']==manifest and proof['job_id']==42
    assert len(calls)==2 # version and one image status even across multiple polls
yes('generated running pod and single lookup across polls',lambda:successful_capture([[],[pod],[pod],[]],'running'))
ended=copy.deepcopy(pod)
ended['status']['phase']='Succeeded'
ended['status']['containerStatuses'][0]['state']={'terminated':{'startedAt':'2026-12-31T14:00:05Z','finishedAt':'2026-12-31T14:00:07Z','exitCode':0}}
yes('short terminated job is observed and authenticated',lambda:successful_capture([[],[ended]],'terminated'))
yes('running to terminated during observation',lambda:successful_capture([[],[pod],[ended]],'running'))
no('non-containerd preflight',lambda:capture([[]],[],ver=version.replace('containerd','other')),'not verified containerd')
no('Kubernetes query stage diagnostic',lambda:capture([[],RuntimeError('secret')],[]),'Kubernetes job pod query failed')
no('existing pod',lambda:capture([[pod]],[]),'Existing AWX job pod')
no('multiple pods',lambda:capture([[],[pod,pod]],[]),'Multiple AWX job pods')
for label,change,reason in [
    ('wrong job name',lambda x:x['metadata'].update(name='automation-job-43-x7k2m'),'name/generateName'),
    ('wrong UID',lambda x:x['metadata'].update(uid='bad'),'pod UID'),
    ('wrong runtime image',lambda x:x['status']['containerStatuses'][0].update(imageID='sha256:'+'b'*64),'image digest differs'),
    ('mutable image',lambda x:x['spec']['containers'][0].update(image=repo+':24.6.1'),'approved isolated runner'),
    ('host PID access',lambda x:x['spec'].update(hostPID=True),'Unexpected job pod access'),
    ('container restart',lambda x:x['status']['containerStatuses'][0].update(restartCount=1),'container state or restart'),
    ('future start',lambda x:x['status']['containerStatuses'][0]['state']['running'].update(startedAt='2026-12-31T14:00:09Z'),'start follows capture'),
    ('missing start',lambda x:x['status']['containerStatuses'][0]['state']['running'].pop('startedAt'),'runtime timestamp unavailable')]:
    wrong=copy.deepcopy(pod);change(wrong)
    no(label,lambda wrong=wrong:capture([[],[wrong]],[]),reason)
wrong=copy.deepcopy(ended);wrong['status']['containerStatuses'][0]['state']['terminated']['finishedAt']='2026-12-31T14:00:04Z'
no('termination precedes start',lambda:capture([[],[wrong]],[]),'termination timestamp differs')
wrong=copy.deepcopy(pod);wrong['status']['containerStatuses'][0]['containerID']='containerd://'+'b'*64
no('replaced container during capture',lambda:capture([[],[pod],[wrong]],[ask(repo+'@'+manifest)]),'container replaced')
wrong=copy.deepcopy(pod);wrong['metadata']['uid']='22222222-2222-3333-4444-555555555555'
no('replaced pod during capture',lambda:capture([[],[pod],[wrong]],[ask(repo+'@'+manifest)]),'Job pod changed')
print(f'PASS {positives} positive and {negatives} negative runtime/image/socket fixtures')
