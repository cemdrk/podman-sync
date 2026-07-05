
build:
	podman build -t myapp .

start: build
	podman kube play mypod.yaml 

stop:
	podman pod stop -a
	podman pod rm -a
	podman rmi myapp
