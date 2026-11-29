# Run Worker

```
docker build . -t pythonworker
docker run -it -e OCTOPUS_API_KEY pythonworker
```

# Run Target

```
docker build -f Dockerfile-target . -t pythontarget
docker run -it -e OCTOPUS_API_KEY pythontarget
```