
build:
	podman build -t myapp .

start: build
	podman kube play mypod.yaml 

stop:
	podman pod stop mypod
	podman pod rm -f mypod
	podman rmi myapp
