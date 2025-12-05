# Makefile
CXX = nvcc
CXXFLAGS = -O2 -gencode arch=compute_70,code=sm_70
TARGET = mps_test

$(TARGET): mps-demo.cu
	$(CXX) $(CXXFLAGS) -o $(TARGET) mps-demo.cu

clean:
	rm -f $(TARGET)

.PHONY: all clean
